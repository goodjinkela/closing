import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Claim, Evidence, GameState } from '../model/Types';
import { CLAIMS, EVIDENCES, KILLER } from '../model/CaseData';
import {
  canAccuse, claimById, confront as doConfront, conflicts, isKnown, judge, place as doPlace,
  talkFlag, unplace
} from '../domain/CaseEngine';

const STORE_NAME: string = 'closing_store';
const KEY_SAVE: string = 'save';
const KEY_UNLOCKED: string = 'unlocked';
const KEY_SETTINGS: string = 'settings';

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
    return this.state.slot > 0 || this.state.talked.length > 0 || this.state.clues.length > 0;
  }

  async newGame(): Promise<void> {
    this.state = new GameState();
    await this.persist();
  }

  async clearAll(): Promise<void> {
    this.state = new GameState();
    this.unlocked = [];
    await this.persist();
  }

  canAct(): boolean {
    return this.state.actions > 0;
  }

  async search(roomId: string): Promise<SearchResult> {
    const found = EVIDENCES.find((e: Evidence) =>
      e.slot === this.state.slot && e.room === roomId && !this.state.hasClue(e.id));
    if (found === undefined) {
      return { ok: false, evidence: null, message: '这里没有可查的东西。' };
    }
    if (!this.canAct()) {
      return { ok: false, evidence: null, message: '这一时段的行动点用完了，先推进时间。' };
    }
    this.state.clues.push(found.id);
    this.state.actions -= 1;
    await this.persist();
    return { ok: true, evidence: found, message: `找到：${found.name}` };
  }

  async talk(who: string): Promise<TalkResult> {
    const flag = talkFlag(who, this.state.slot);
    const claims = CLAIMS.filter((c: Claim) => c.who === who && c.slot === this.state.slot);
    if (this.state.hasFlag(flag)) {
      return { ok: true, message: '已经问过了，他没有更多要说的。', claims: claims.filter((c: Claim) => isKnown(this.state, c)) };
    }
    if (!this.canAct()) {
      return { ok: false, message: '行动点用完了。', claims: [] };
    }
    this.state.actions -= 1;
    this.state.flags.push(flag);
    await this.persist();
    const known = claims.filter((c: Claim) => isKnown(this.state, c));
    return { ok: true, message: `记下了${known.length}条证词。`, claims: known };
  }

  async nextSlot(): Promise<void> {
    if (this.state.slot < 2) {
      this.state.slot += 1;
      this.state.actions = 2;
      await this.persist();
    }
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

  async accuse(killerId: string, reasonId: string): Promise<string> {
    const ending = judge(killerId, reasonId);
    this.state.accused = killerId;
    this.state.reason = reasonId;
    this.state.ending = ending;
    if (this.unlocked.indexOf(ending) < 0) {
      this.unlocked.push(ending);
    }
    if (ending === 'truth' && this.unlocked.indexOf('truth') < 0) {
      this.unlocked.push('truth');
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
