import { ACCUSE_MIN_CONFRONTS, ACCUSE_MIN_EVIDENCE, CLAIMS, EVIDENCES, KILLER, ACCOMPLICE, KEY_CONFLICTS, isSilencedBy } from '../model/CaseData';
import { Claim, Conflict, Evidence, GameState, Place } from '../model/Types';

export function claimById(id: string): Claim | undefined {
  return CLAIMS.find((c: Claim) => c.id === id);
}

export function evidenceById(id: string): Evidence | undefined {
  return EVIDENCES.find((e: Evidence) => e.id === id);
}

function needSatisfied(state: GameState, need: string): boolean {
  if (need.length === 0) {
    return true;
  }
  if (need.startsWith('clue:')) {
    return state.hasClue(need.substring(5));
  }
  if (need.startsWith('confront:')) {
    return state.hasFlag(need);
  }
  if (need.startsWith('present:')) {
    return state.hasFlag(`present:${need.substring(8)}`);
  }
  return false;
}

export function talkFlag(who: string, slot: number): string {
  return `talk:${who}:${slot}`;
}

export function askFlag(claimId: string): string {
  return `ask:${claimId}`;
}

export function claimAvailable(state: GameState, claim: Claim): boolean {
  return needSatisfied(state, claim.need);
}

export function isKnown(state: GameState, claim: Claim): boolean {
  if (!state.hasFlag(askFlag(claim.id))) {
    return false;
  }
  return needSatisfied(state, claim.need);
}

export function knownClaims(state: GameState): Claim[] {
  return CLAIMS.filter((c: Claim) => isKnown(state, c));
}

export function placedClaimIds(state: GameState): string[] {
  return state.placed.map((p: Place) => p.claimId);
}

export function placeOfClaim(state: GameState, claimId: string): Place | undefined {
  return state.placed.find((p: Place) => p.claimId === claimId);
}

export function place(state: GameState, claimId: string, slot: number, room: string): void {
  const rest = state.placed.filter((p: Place) => p.claimId !== claimId);
  rest.push(new Place(claimId, slot, room));
  state.placed = rest;
}

export function unplace(state: GameState, claimId: string): void {
  state.placed = state.placed.filter((p: Place) => p.claimId !== claimId);
}

function placedAt(state: GameState, who: string, slot: number, room: string): boolean {
  return state.placed.some((p: Place) => {
    const c = claimById(p.claimId);
    return c !== undefined && c.who === who && p.slot === slot && p.room === room;
  });
}

function claimPlaced(state: GameState, claimId: string): boolean {
  return state.placed.some((p: Place) => p.claimId === claimId);
}

export function conflicts(state: GameState): Conflict[] {
  const list: Conflict[] = [];
  const clue = (id: string): boolean => state.hasClue(id);

  if (clue('e_torch') && claimPlaced(state, 'g2')) {
    list.push({
      id: 'x_torch',
      title: '手电在书库',
      detail: '保安说手电没离开过他，可值勤 03 的手电落在书库书架后，灯还亮着。',
      ties: ['e_torch', 'g2']
    });
  }
  if (clue('e_sheet') && claimPlaced(state, 'g1')) {
    list.push({
      id: 'x_sheet',
      title: '巡逻表的补写',
      detail: '21:05 那一栏是后来补的。保安说自己一直守在入口，笔迹却对不上。',
      ties: ['e_sheet', 'g1']
    });
  }
  if (clue('e_cctv') && placedAt(state, 'librarian', 1, 'office')) {
    list.push({
      id: 'x_cctv',
      title: '十二分钟的空白',
      detail: '书库画面黑了十二分钟。管理员说自己在管理员室，监控主机却只有办公室能操作。',
      ties: ['e_cctv', 'l2']
    });
  }
  if (clue('e_ledger') && claimPlaced(state, 'l3')) {
    list.push({
      id: 'x_ledger',
      title: '被撕掉的最后一页',
      detail: '管理员说最后一页是馆长自己撕的。账本前面却记着保安经手的珍本。',
      ties: ['e_ledger', 'l3']
    });
  }
  if (clue('e_knife') && claimPlaced(state, 'g3')) {
    list.push({
      id: 'x_knife',
      title: '裁纸刀上的纤维',
      detail: '保安说发现遗体时才第一次进书库，裁纸刀上却缠着他的黑手套纤维。',
      ties: ['e_knife', 'g3']
    });
  }
  if (clue('e_door') && claimPlaced(state, 'p3')) {
    list.push({
      id: 'x_door',
      title: '后门的脚步',
      detail: '画家听见有人从后门跑出去，后门的锁扣也留着新痕。',
      ties: ['e_door', 'p3']
    });
  }

  const keys: string[] = [];
  state.placed.forEach((p: Place) => {
    const c = claimById(p.claimId);
    if (c !== undefined) {
      const k = `${c.who}-${p.slot}`;
      if (keys.indexOf(k) < 0) {
        keys.push(k);
      }
    }
  });
  keys.forEach((k: string) => {
    const parts = k.split('-');
    const who = parts[0];
    const slot = Number(parts[1]);
    const rooms: string[] = [];
    state.placed.forEach((p: Place) => {
      const c = claimById(p.claimId);
      if (c !== undefined && c.who === who && p.slot === slot && rooms.indexOf(p.room) < 0) {
        rooms.push(p.room);
      }
    });
    if (rooms.length > 1) {
      list.push({
        id: `x_dup_${who}_${slot}`,
        title: '同一个人，两个位置',
        detail: '同一个时段里，这个人被摆在了两个地方。',
        ties: []
      });
    }
  });
  return list;
}

export function guardConflicts(list: Conflict[]): Conflict[] {
  return list.filter((c: Conflict) => ['x_torch', 'x_sheet', 'x_cctv', 'x_knife'].indexOf(c.id) >= 0);
}

export function canAccuse(state: GameState): boolean {
  return state.clues.length >= ACCUSE_MIN_EVIDENCE && keyConfrontCount(state) >= ACCUSE_MIN_CONFRONTS;
}

export function keyConfrontCount(state: GameState): number {
  let count = 0;
  for (let i = 0; i < state.confronted.length; i++) {
    if (KEY_CONFLICTS.indexOf(state.confronted[i]) >= 0) {
      count += 1;
    }
  }
  return count;
}

export function confront(state: GameState, conflictId: string): string {
  if (state.confronted.indexOf(conflictId) < 0) {
    state.confronted.push(conflictId);
    state.flags.push(`confront:${conflictId}`);
  }
  if (conflictId === 'x_torch') {
    return '保安的眼神闪了一下。「……我进过书库。就一眼。」';
  }
  if (conflictId === 'x_sheet') {
    return '保安把巡逻表翻过去：「表是后来补的，谁记得那么清。」';
  }
  if (conflictId === 'x_cctv') {
    return '保安抬头看了看摄像头：「那十二分钟，机器自己坏了。」';
  }
  if (conflictId === 'x_knife') {
    return '保安盯着裁纸刀：「这不是我的。」';
  }
  return '你把这条矛盾摆在他面前，他没有立刻回答。';
}

export function judge(ids: string[], evidenceIds?: string[]): string {
  if (evidenceIds === undefined) {
    if (ids.indexOf('painter') >= 0 || ids.indexOf('reporter') >= 0) {
      return 'bad';
    }
    if (ids.indexOf(KILLER) >= 0 && ids.indexOf(ACCOMPLICE) >= 0) {
      return 'truth';
    }
    if (ids.indexOf(KILLER) >= 0) {
      return 'normal_a';
    }
    if (ids.indexOf(ACCOMPLICE) >= 0) {
      return 'normal_b';
    }
    return 'bad';
  }
  if (ids.length === 0) {
    return 'bad';
  }
  if (ids.length === 1) {
    const who = ids[0];
    const e = evidenceIds.length > 0 ? evidenceIds[0] : '';
    if (who === KILLER) {
      return isSilencedBy(who, e) ? 'normal_a' : 'bad';
    }
    if (who === ACCOMPLICE) {
      return isSilencedBy(who, e) ? 'normal_b' : 'bad';
    }
    return 'bad';
  }
  const main = ids[0];
  const accomplice = ids[1];
  if (main !== KILLER || accomplice !== ACCOMPLICE) {
    return 'bad';
  }
  const mainOk = evidenceIds.length > 0 && isSilencedBy(main, evidenceIds[0]);
  const acOk = evidenceIds.length > 1 && isSilencedBy(accomplice, evidenceIds[1]);
  if (mainOk && acOk) {
    return 'truth';
  }
  if (mainOk) {
    return 'normal_a';
  }
  if (acOk) {
    return 'normal_b';
  }
  return 'bad';
}
