import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Claim, Evidence, GameState } from '../model/Types';
import { CLAIMS, EVIDENCES, KILLER, isSilencedBy, presentLine } from '../model/CaseData';
import {
  canAccuse, claimById, confront as doConfront, conflicts, isKnown, judge, place as doPlace,
  talkFlag, unplace
} from '../domain/CaseEngine';

const STORE_NAME: string = 'closing_store';
const KEY_SAVE: string = 'save';
const KEY_UNLOCKED: string = 'unlocked';
const KEY_SETTINGS: string = 'settings';
const KEY_MANUAL_PREFIX: string = 'manual_';

export interface SearchResult {
  ok: boolean;
  evidence: Evidence | null;
  message: string;
}

export interface TalkResult {
  ok: boolean;
  message: string;
  claims: Claim[];
}

export class GameService {
  private static instance: GameService | null = null;
  state: GameState = new GameState();
  unlocked: string[] = [];
  private store: preferences.Preferences | null = null;

  static get(): GameService {
    if (GameService.instance === null) {
      GameService.instance = new GameService();
    }
    return GameService.instance;
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    if (this.store !== null) {
      return;
    }
    this.store = await preferences.getPreferences(context, STORE_NAME);
    const raw = await this.store.get(KEY_SAVE, '');
    if (typeof raw === 'string' && raw.length > 0) {
      this.state = GameState.parse(raw as string);
    }
    const unlockedRaw = await this.store.get(KEY_UNLOCKED, '[]');
    if (typeof unlockedRaw === 'string') {
      try {
        this.unlocked = JSON.parse(unlockedRaw as string) as string[];
      } catch (e) {
        this.unlocked = [];
      }
    }
  }

  async persist(): Promise<void> {
    if (this.store === null) {
      return;
    }
    await this.store.put(KEY_SAVE, JSON.stringify(this.state));
    await this.store.put(KEY_UNLOCKED, JSON.stringify(this.unlocked));
    await this.store.flush();
  }

  hasSave(): boolean {
    return this.state.clues.length > 0 || this.state.flags.length > 0 ||
      this.state.placed.length > 0 || this.state.ending.length > 0;
  }

  async newGame(): Promise<void> {
    this.state = new GameState();
    this.state.slot = 0;
    await this.persist();
  }

  async clearAll(): Promise<void> {
    this.state = new GameState();
    this.unlocked = [];
    for (let i = 0; i < 3; i++) {
      if (this.store !== null) {
        await this.store.put(KEY_MANUAL_PREFIX + i, '');
      }
    }
    await this.persist();
  }

  async manualSave(index: number): Promise<boolean> {
    if (this.store === null || index < 0 || index > 2) {
      return false;
    }
    await this.store.put(KEY_MANUAL_PREFIX + index, JSON.stringify(this.state));
    await this.store.flush();
    return true;
  }

  async manualLoad(index: number): Promise<boolean> {
    if (this.store === null || index < 0 || index > 2) {
      return false;
    }
    const raw = await this.store.get(KEY_MANUAL_PREFIX + index, '');
    if (typeof raw !== 'string' || raw.length === 0) {
      return false;
    }
    this.state = GameState.parse(raw as string);
    await this.persist();
    return true;
  }

  async manualHas(index: number): Promise<boolean> {
    if (this.store === null || index < 0 || index > 2) {
      return false;
    }
    const raw = await this.store.get(KEY_MANUAL_PREFIX + index, '');
    return typeof raw === 'string' && raw.length > 0;
  }

  canAct(): boolean {
    return true;
  }

  async search(roomId: string): Promise<SearchResult> {
    const found = EVIDENCES.find((e: Evidence) => e.room === roomId && !this.state.hasClue(e.id));
    if (found === undefined) {
      return { ok: false, evidence: null, message: '这里没有可查的东西了。' };
    }
    this.state.clues.push(found.id);
    await this.persist();
    return { ok: true, evidence: found, message: `找到：${found.name}` };
  }

  async searchRoom(roomId: string): Promise<Evidence[]> {
    const found = EVIDENCES.filter((e: Evidence) => e.room === roomId && !this.state.hasClue(e.id));
    found.forEach((e: Evidence) => {
      this.state.clues.push(e.id);
    });
    if (found.length > 0) {
      await this.persist();
    }
    return found;
  }

  async talk(who: string): Promise<TalkResult> {
    const claims = CLAIMS.filter((c: Claim) => c.who === who);
    for (let s = 0; s < 3; s++) {
      const flag = talkFlag(who, s);
      if (!this.state.hasFlag(flag)) {
        this.state.flags.push(flag);
      }
    }
    await this.persist();
    const known = claims.filter((c: Claim) => isKnown(this.state, c));
    return { ok: true, message: '记下了对话。', claims: known };
  }

  async presentEvidence(who: string, evidenceId: string): Promise<string> {
    const flag = `present:${who}:${evidenceId}`;
    if (!this.state.hasFlag(flag)) {
      this.state.flags.push(flag);
    }
    await this.persist();
    return presentLine(who, evidenceId);
  }

  async nextSlot(): Promise<void> {
    // 新版本不再推进时间
  }

  async placeClaim(claimId: string, slot: number, room: string): Promise<void> {
    doPlace(this.state, claimId, slot, room);
    await this.persist();
  }

  async removeClaim(claimId: string): Promise<void> {
    unplace(this.state, claimId);
    await this.persist();
  }

  async confront(conflictId: string): Promise<string> {
    const line = doConfront(this.state, conflictId);
    await this.persist();
    return line;
  }

  currentConflicts() {
    return conflicts(this.state);
  }

  readyToAccuse(): boolean {
    return canAccuse(this.state);
  }

  async accuse(ids: string[]): Promise<string> {
    const ending = judge(ids);
    this.state.accused = ids.join(',');
    this.state.reason = '';
    this.state.ending = ending;
    if (this.unlocked.indexOf(ending) < 0) {
      this.unlocked.push(ending);
    }
    await this.persist();
    return ending;
  }

  killerId(): string {
    return KILLER;
  }

  claim(id: string): Claim | undefined {
    return claimById(id);
  }
}
