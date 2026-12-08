import { describe, expect, it } from '@ohos/hypium';
import { CLAIMS, EVIDENCES } from '../../../../main/ets/model/CaseData';
import { canAccuse, conflicts, judge, place } from '../../../../main/ets/domain/CaseEngine';
import { GameState } from '../../../../main/ets/model/Types';

export default function caseEngineTest() {
  describe('CaseEngine', () => {
    it('手电与保安证词构成矛盾', 0, () => {
      const s = new GameState();
      s.flags.push('talk:guard:0');
      s.clues.push('e_torch');
      place(s, 'g2', 1, 'entrance');
      const list = conflicts(s);
      expect(list.some((c) => c.id === 'x_torch')).assertTrue();
    });

    it('空白格不放证词就没有矛盾', 0, () => {
      const s = new GameState();
      s.clues.push('e_torch');
      expect(conflicts(s).length).toBe(0);
    });

    it('同一人同一时段两个房间判为冲突', 0, () => {
      const s = new GameState();
      s.clues.push('e_torch');
      place(s, 'g2', 1, 'entrance');
      place(s, 'g4', 1, 'stacks');
      const list = conflicts(s);
      expect(list.some((c) => c.id === 'x_dup_guard_1')).assertTrue();
    });

    it('凶手正确且理由成立才是真相', 0, () => {
      expect(judge('guard', 'x_torch')).toBe('truth');
      expect(judge('guard', 'x_door')).toBe('lucky');
      expect(judge('painter', 'x_torch')).toBe('wrong');
      expect(judge('eye', 'x_torch')).toBe('silence');
    });

    it('关键线索确实存在于数据表', 0, () => {
      expect(EVIDENCES.length >= 4).assertTrue();
      expect(CLAIMS.length >= 10).assertTrue();
    });
  });
}
