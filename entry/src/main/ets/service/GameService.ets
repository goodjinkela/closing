import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Claim, Ending, Evidence, GameState } from '../model/Types';
import { CLAIMS, ENDINGS, EVIDENCES, KILLER, isSilencedBy, presentLine } from '../model/CaseData';
import {
  askFlag, canAccuse, claimAvailable, claimById, confront as doConfront, conflicts, isKnown, judge,
  place as doPlace, knownClaims, unplace, keyConfrontCount
} from '../domain/CaseEngine';

const STORE_NAME: string = 'closing_store';
const KEY_SAVE: string = 'save';
const KEY_UNLOCKED: string = 'unlocked';
const KEY_SETTINGS: string = 'settings';
const KEY_MANUAL_PREFIX: string = 'manual_';
const KEY_META_PREFIX: string = 'manual_meta_';

export interface ManualSlot {
  index: number;
  exists: boolean;
  savedAt: number;
  clueCount: number;
  claimCount: number;
  placedCount: number;
  finished: boolean;
  endingTitle: string;
}

interface ManualMeta {
  savedAt: number;
  clueCount: number;
  claimCount: number;
  placedCount: number;
  finished: boolean;
  endingTitle: string;
}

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

export interface ConfrontResult {
  ok: boolean;
  message: string;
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
    this.state.actions = 3;
    await this.persist();
  }

  async clearAll(): Promise<void> {
    this.state = new GameState();
    this.unlocked = [];
    for (let i = 0; i < 3; i++) {
      if (this.store !== null) {
        await this.store.put(KEY_MANUAL_PREFIX + i, '');
        await this.store.put(KEY_META_PREFIX + i, '');
      }
    }
    await this.persist();
  }

  async manualSave(index: number): Promise<boolean> {
    if (this.store === null || index < 0 || index > 2) {
      return false;
    }
    await this.store.put(KEY_MANUAL_PREFIX + index, JSON.stringify(this.state));
    const meta: ManualMeta = {
      savedAt: Date.now(),
      clueCount: this.state.clues.length,
      claimCount: knownClaims(this.state).length,
      placedCount: this.state.placed.length,
      finished: this.state.ending.length > 0,
      endingTitle: this.endingTitle(this.state.ending)
    };
    await this.store.put(KEY_META_PREFIX + index, JSON.stringify(meta));
    await this.store.flush();
    return true;
  }

  private endingTitle(id: string): string {
    const found = ENDINGS.find((e: Ending) => e.id === id);
    return found === undefined ? '' : found.title;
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

  async manualDelete(index: number): Promise<void> {
    if (this.store === null || index < 0 || index > 2) {
      return;
    }
    await this.store.put(KEY_MANUAL_PREFIX + index, '');
    await this.store.put(KEY_META_PREFIX + index, '');
    await this.store.flush();
  }

  async manualSlots(): Promise<ManualSlot[]> {
    const result: ManualSlot[] = [];
    for (let i = 0; i < 3; i++) {
      if (this.store === null) {
        result.push({ index: i, exists: false, savedAt: 0, clueCount: 0, claimCount: 0, placedCount: 0, finished: false, endingTitle: '' });
        continue;
      }
      const raw = await this.store.get(KEY_MANUAL_PREFIX + i, '');
      if (typeof raw !== 'string' || raw.length === 0) {
        result.push({ index: i, exists: false, savedAt: 0, clueCount: 0, claimCount: 0, placedCount: 0, finished: false, endingTitle: '' });
        continue;
      }
      const saved = GameState.parse(raw as string);
      let meta: ManualMeta = {
        savedAt: 0,
        clueCount: saved.clues.length,
        claimCount: knownClaims(saved).length,
        placedCount: saved.placed.length,
        finished: saved.ending.length > 0,
        endingTitle: this.endingTitle(saved.ending)
      };
      const metaRaw = await this.store.get(KEY_META_PREFIX + i, '');
      if (typeof metaRaw === 'string' && metaRaw.length > 0) {
        try {
          meta = JSON.parse(metaRaw as string) as ManualMeta;
        } catch (e) {
          // 使用从存档内容推导出的信息
        }
      }
      result.push({
        index: i,
        exists: true,
        savedAt: meta.savedAt,
        clueCount: meta.clueCount,
        claimCount: meta.claimCount,
        placedCount: meta.placedCount,
        finished: meta.finished,
        endingTitle: meta.endingTitle
      });
    }
    return result;
  }

  canAct(): boolean {
    return this.state.actions > 0;
  }

  async search(roomId: string): Promise<SearchResult> {
    const found = EVIDENCES.find((e: Evidence) => e.room === roomId && !this.state.hasClue(e.id));
    if (found === undefined) {
      return { ok: false, evidence: null, message: '这里没有可查的东西了。' };
    }
    if (!this.canAct()) {
      return { ok: false, evidence: null, message: '这个时段已经没有行动次数了，先进入下一时段。' };
    }
    this.state.clues.push(found.id);
    this.state.actions -= 1;
    await this.persist();
    return { ok: true, evidence: found, message: `找到：${found.name}` };
  }

  async searchRoom(roomId: string): Promise<Evidence[]> {
    const found = EVIDENCES.filter((e: Evidence) =>
      e.room === roomId && e.slot === this.state.slot && !this.state.hasClue(e.id));
    if (found.length === 0 || !this.canAct()) {
      return [];
    }
    found.forEach((e: Evidence) => {
      this.state.clues.push(e.id);
    });
    this.state.actions -= 1;
    await this.persist();
    return found;
  }

  async talk(who: string): Promise<TalkResult> {
    const known = CLAIMS.filter((c: Claim) => c.who === who && isKnown(this.state, c));
    return { ok: true, message: '', claims: known };
  }

  async askClaim(claimId: string): Promise<TalkResult> {
    const claim = CLAIMS.find((c: Claim) => c.id === claimId);
    if (claim === undefined) {
      return { ok: false, message: '没有这条线索。', claims: [] };
    }
    if (!claimAvailable(this.state, claim)) {
      return { ok: false, message: '他还不会回答这个问题。', claims: [] };
    }
    const flag = askFlag(claim.id);
    if (this.state.hasFlag(flag)) {
      return { ok: true, message: '', claims: CLAIMS.filter((c: Claim) => c.who === claim.who && isKnown(this.state, c)) };
    }
    if (!this.canAct()) {
      return { ok: false, message: '这个时段已经没有行动次数了，先进入下一时段。', claims: [] };
    }
    this.state.flags.push(flag);
    this.state.actions -= 1;
    await this.persist();
    const known = CLAIMS.filter((c: Claim) => c.who === claim.who && isKnown(this.state, c));
    return { ok: true, message: '', claims: known };
  }

  async presentEvidence(who: string, evidenceId: string): Promise<string> {
    const flag = `present:${who}:${evidenceId}`;
    if (!this.state.hasFlag(flag)) {
      this.state.flags.push(flag);
    }
    await this.persist();
    return presentLine(who, evidenceId);
  }

    async nextSlot(): Promise<boolean> {
      let missed = false;
      if (this.state.slot < 2) {
        missed = EVIDENCES.some((e: Evidence) =>
          e.slot === this.state.slot && !this.state.hasClue(e.id));
        this.state.slot += 1;
        this.state.actions = 3;
        await this.persist();
      }
      return missed;
    }

  async placeClaim(claimId: string, slot: number, room: string): Promise<void> {
    doPlace(this.state, claimId, slot, room);
    await this.persist();
  }

  async removeClaim(claimId: string): Promise<void> {
    unplace(this.state, claimId);
    await this.persist();
  }

  async confront(conflictId: string): Promise<ConfrontResult> {
    const already = this.state.confronted.indexOf(conflictId) >= 0;
    if (!already && !this.canAct()) {
      return { ok: false, message: '这个时段已经没有行动次数了，先进入下一时段。' };
    }
    const line = doConfront(this.state, conflictId);
    if (!already) {
      this.state.actions -= 1;
    }
    await this.persist();
    return { ok: true, message: line };
  }

  currentConflicts() {
    return conflicts(this.state);
  }

  readyToAccuse(): boolean {
    return canAccuse(this.state);
  }

  keyConfronts(): number {
    return keyConfrontCount(this.state);
  }

  async accuse(ids: string[], evidenceIds?: string[]): Promise<string> {
    const ending = judge(ids, evidenceIds);
    this.state.accused = ids.join(',');
    this.state.reason = evidenceIds === undefined ? '' : evidenceIds.join(',');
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
