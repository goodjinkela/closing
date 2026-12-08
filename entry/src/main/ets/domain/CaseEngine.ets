import { CLAIMS, EVIDENCES } from '../model/CaseData';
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
  return false;
}

export function talkFlag(who: string, slot: number): string {
  return `talk:${who}:${slot}`;
}

export function isKnown(state: GameState, claim: Claim): boolean {
  if (!state.hasFlag(talkFlag(claim.who, claim.slot))) {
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
      detail: '保安说他没进过书库，可他的手电落在书架后，灯还亮着。',
      ties: ['e_torch', 'g2']
    });
  }
  if (clue('e_sheet') && claimPlaced(state, 'g2')) {
    list.push({
      id: 'x_sheet',
      title: '巡逻表的补写',
      detail: '23:05 那一栏是后来补的。保安在给自己造不在场证明。',
      ties: ['e_sheet', 'g2']
    });
  }
  if (clue('e_cctv') && placedAt(state, 'guard', 1, 'entrance')) {
    list.push({
      id: 'x_cctv',
      title: '十二分钟的空白',
      detail: '23:00 到 23:12，书库画面全黑。保安说他一直在入口，可入口的监控没断。',
      ties: ['e_cctv', 'g2']
    });
  }
  if (clue('e_door') && claimPlaced(state, 'a1')) {
    list.push({
      id: 'x_door',
      title: '后门没有锁',
      detail: '天使说后门虚掩，锁扣上有新痕。保安却说他锁好了大门。',
      ties: ['e_door', 'a1']
    });
  }
  if (clue('e_ledger') && claimPlaced(state, 'l2')) {
    list.push({
      id: 'x_ledger',
      title: '被撕掉的最后一页',
      detail: '账本最后一页不见了。馆长要核的那笔账，也许就是动机。',
      ties: ['e_ledger', 'l2']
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
  return list.filter((c: Conflict) => ['x_torch', 'x_sheet', 'x_cctv'].indexOf(c.id) >= 0);
}

export function canAccuse(state: GameState): boolean {
  return state.slot >= 2 && conflicts(state).length >= 2;
}

export function confront(state: GameState, conflictId: string): string {
  if (state.confronted.indexOf(conflictId) < 0) {
    state.confronted.push(conflictId);
  }
  state.flags.push(`confront:${conflictId}`);
  if (conflictId === 'x_torch') {
    return '保安的眼神闪了一下。「……我进过书库。就一眼。」';
  }
  if (conflictId === 'x_sheet') {
    return '保安把巡逻表翻过去：「表是后来补的，谁记得那么清。」';
  }
  if (conflictId === 'x_cctv') {
    return '保安抬头看了看摄像头：「那十二分钟，机器自己坏了。」';
  }
  return '你把这条矛盾摆在他面前，他没有立刻回答。';
}

export function judge(killerId: string, reasonId: string): string {
  if (killerId === 'eye') {
    return 'silence';
  }
  if (killerId !== 'guard') {
    return 'wrong';
  }
  if (['x_torch', 'x_sheet', 'x_cctv'].indexOf(reasonId) >= 0) {
    return 'truth';
  }
  return 'lucky';
}
