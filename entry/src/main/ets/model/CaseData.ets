import { Character, Claim, Ending, Evidence, Room } from './Types';

export const SLOT_NAMES: string[] = ['21:00 · 闭馆与命案', '23:00 · 停电', '01:00 · 天亮之前'];

export const ROOMS: Room[] = [
  { id: 'entrance', name: '入口', x: 41, y: 78, w: 20, h: 12 },
  { id: 'reading', name: '阅览区', x: 24, y: 26, w: 36, h: 40 },
  { id: 'stacks', name: '书库', x: 74, y: 24, w: 20, h: 42 },
  { id: 'office', name: '图书管理员室', x: 33, y: 60, w: 13, h: 21 },
  { id: 'director', name: '办公室', x: 11, y: 60, w: 19, h: 21 },
  { id: 'art', name: '画册区', x: 11, y: 26, w: 9, h: 32 }
];

// 玩家是天使；其余四人是嫌疑人
export const PLAYER_ID: string = 'angel';
export const PLAYER_NAME: string = '天使';

export const CHARS: Character[] = [
  {
    id: 'guard', name: '保安', role: '今晚值班的人',
    avatar: $r('app.media.av_guard'), portrait: $r('app.media.av_guard'),
    desc: '巡逻、锁门、看监控。他说自己一直守在入口。'
  },
  {
    id: 'librarian', name: '图书管理员', role: '报案人',
    avatar: $r('app.media.av_librarian'), portrait: $r('app.media.av_librarian'),
    desc: '21:00 在书库发现馆长遗体，是今晚第一个喊人的人。'
  },
  {
    id: 'painter', name: '画家', role: '来查画册的人',
    avatar: $r('app.media.av_painter'), portrait: $r('app.media.av_painter'),
    desc: '在画册区待了一整晚，说停电时在书库找书。'
  },
  {
    id: 'reporter', name: '记者', role: '不请自来',
    avatar: $r('app.media.av_reporter'), portrait: $r('app.media.av_reporter'),
    desc: '说在写稿，可停电时他听见了管理室方向的争吵。'
  }
];

// 四名嫌疑人都在场，不再按时间推进
export const PRESENCE: string[][] = [
  ['guard', 'librarian', 'painter', 'reporter'],
  ['guard', 'librarian', 'painter', 'reporter'],
  ['guard', 'librarian', 'painter', 'reporter']
];

export const EVIDENCES: Evidence[] = [
  {
    id: 'e_door', name: '后门锁扣', slot: 0, room: 'stacks',
    text: '书库后门的锁扣被人撬过，留着一道新痕。有人今晚从这里进出过。', target: '',
    image: $r('app.media.ev_door')
  },
  {
    id: 'e_torch', name: '手电', slot: 1, room: 'stacks',
    text: '手电落在书架后，灯还亮着。灯罩上有编号：值勤 03。是保安的手电。', target: 'guard',
    image: $r('app.media.ev_torch')
  },
  {
    id: 'e_sheet', name: '巡逻表', slot: 1, room: 'entrance',
    text: '21:05 那一栏的字迹比别行新，墨还没干透。保安在给自己补不在场证明。', target: 'guard',
    image: $r('app.media.ev_sheet')
  },
  {
    id: 'e_cctv', name: '监控主机', slot: 1, room: 'director',
    text: '21:00 到 21:12，书库那一路的画面全是黑的。只有办公室的主机可以操作。', target: 'librarian',
    image: $r('app.media.ev_cctv')
  },
  {
    id: 'e_ledger', name: '账本', slot: 2, room: 'director',
    text: '账本最后一页被撕掉了，只剩下毛边。前面的账目里，有几本珍本被保安经手借出。', target: 'guard',
    image: $r('app.media.ev_ledger')
  },
  {
    id: 'e_knife', name: '裁纸刀', slot: 0, room: 'stacks',
    text: '书库防火门后找到一把裁纸刀，刃口有血。刀柄上缠着保安的黑色手套纤维。', target: 'guard',
    image: $r('app.media.ev_knife')
  }
];

export const CLAIMS: Claim[] = [
  {
    id: 'g1', who: 'guard', slot: 0, room: 'entrance',
    text: '二十一点闭馆后我锁了大门，一直守在入口，没进过书库。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'l1', who: 'librarian', slot: 0, room: 'office',
    text: '二十一点我去书库叫馆长，推开门就看见他倒在地上了。',
    tag: '报案', need: '', secret: false
  },
  {
    id: 'p1', who: 'painter', slot: 0, room: 'art',
    text: '闭馆前我在画册区临摹，听见书库那边有人在争吵。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'r1', who: 'reporter', slot: 0, room: 'reading',
    text: '二十一点我在阅览区写稿，没看见谁进出书库。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'g2', who: 'guard', slot: 1, room: 'entrance',
    text: '二十三点停电时我拿着手电守在入口，手电没离开过我。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'l2', who: 'librarian', slot: 1, room: 'office',
    text: '二十三点停电时我一直在图书管理员室，没去过办公室，也没动过监控。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'p2', who: 'painter', slot: 1, room: 'stacks',
    text: '停电时我在书库找画册，看见一道手电光从书架后扫过。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'r2', who: 'reporter', slot: 1, room: 'reading',
    text: '二十三点停电时我听见管理室那边有人在吵。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'g3', who: 'guard', slot: 2, room: 'stacks',
    text: '发现遗体时我才第一次进书库，之前没碰过任何东西。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'l3', who: 'librarian', slot: 2, room: 'director',
    text: '账本最后一页是馆长自己撕掉的，我什么都不知道。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'p3', who: 'painter', slot: 2, room: 'art',
    text: '后来我听见有人从后门跑出去，脚步很急。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'r3', who: 'reporter', slot: 2, room: 'reading',
    text: '后来我看见保安从书库方向回来，手套是湿的。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'g4', who: 'guard', slot: 0, room: 'stacks',
    text: '……好吧，二十一点我确实进过书库。就一会儿。',
    tag: '改口', need: 'present:guard:e_torch', secret: true
  }
];

export const ENDINGS: Ending[] = [
  {
    id: 'truth', title: '真相', sub: '凶手与共犯',
    text: '天亮之前，你指出了保安和图书管理员。保安承认用裁纸刀杀害了馆长；图书管理员承认补写巡逻表、抹掉监控。两个人在天亮前被带走。图书馆重新开门时，书架上的灰被掸干净，没有人再提起那晚。'
  },
  {
    id: 'normal_a', title: '普通结局', sub: '只抓住了凶手',
    text: '你指认了保安。他承认了杀人，也承认了那把裁纸刀。可图书管理员只是站在人群后面，说了一句「我什么也没看见」。你回头时，她已经把那页纸折好，收进了口袋。天亮时，警察带走了保安。她照常翻开账本，像什么都没发生。真相少了一半，剩下的那一半，以后也不会有人再翻。'
  },
  {
    id: 'normal_b', title: '普通结局', sub: '只抓住了共犯',
    text: '你指认了图书管理员。她低头承认，巡逻表是她补的，监控是她抹的。可她没有说出那个名字。天亮时，保安还站在入口，替所有人开门。阳光照进来，他的影子压在门槛上。书库的门重新锁上。真相被留在了门里面，而凶手，留在了门外面。'
  },
  {
    id: 'bad', title: '坏结局', sub: '抓错了人',
    text: '你指认了一个无辜的人。真正的凶手站在人群里，没有说话。共犯替他把账本合上，像合上一口棺材。天亮时，警察带走了那个说不清自己在哪里的人。图书馆照常开门，书架上的灰被掸干净，没有人再提起那晚。你活了下来。可这个馆里，再也没有人需要真相了。'
  }
];

export const KILLER = 'guard';
export const ACCUSE_MIN_EVIDENCE: number = 4;
export const ACCUSE_MIN_CONFRONTS: number = 2;
export const KEY_CONFLICTS: string[] = ['x_torch', 'x_sheet', 'x_cctv', 'x_ledger', 'x_knife'];
export const ACCOMPLICE = 'librarian';
export const DEATH_ROOM = 'stacks';
export const VICTIM_NAME = '馆长';
export const VICTIM_AVATAR: Resource = $r('app.media.av_director');

export function truthNarration(reason: string): string {
  return reason;
}

export function rebuttalLine(who: string): string {
  if (who === 'guard') {
    return '我整晚都守在入口，手电没离开过我。你凭什么说我去过书库？';
  }
  if (who === 'librarian') {
    return '我一直在图书管理员室，监控坏了跟我有什么关系？';
  }
  if (who === 'painter') {
    return '我只是来查画册的，闭馆后就没进过书库。';
  }
  return '我只是在阅览区写稿，什么都没看见。';
}

export function keyEvidence(who: string): string[] {
  if (who === 'guard') {
    return ['e_torch'];
  }
  if (who === 'librarian') {
    return ['e_cctv'];
  }
  return [];
}

export function isSilencedBy(who: string, evidenceId: string): boolean {
  return keyEvidence(who).indexOf(evidenceId) >= 0;
}

export function presentLine(who: string, evidenceId: string): string {
  if (isSilencedBy(who, evidenceId)) {
    if (who === 'guard') {
      return '保安盯着那盏灯，很久没有说话。\n「……手电。我承认，我去过书库。」';
    }
    if (who === 'librarian') {
      return '图书管理员看了一眼主机，手指蜷了起来。\n「……监控主机在办公室。只有我有钥匙。」';
    }
    return '他低下了头，没有再反驳。';
  }
  const evName = evidenceName(evidenceId);
  if (who === 'guard') {
    return `保安把${evName}拿在手里看了看，又放回去：「你拿这个来问我？」`;
  }
  if (who === 'librarian') {
    return `图书管理员扫了一眼${evName}，语气很轻：「这个我见是见过。你想问什么？」`;
  }
  if (who === 'painter') {
    return `画家歪了歪头，看着${evName}：「画册里可没有这个。你是从哪儿找到的？」`;
  }
  return `记者凑近看了看${evName}：「这东西，你是从哪儿找到的？」`;
}

// 每个时段，每个人在哪（保留给旧页面兼容）
export const WHERE: string[][] = [
  ['guard:entrance', 'librarian:office', 'painter:art', 'reporter:reading'],
  ['guard:entrance', 'librarian:office', 'painter:stacks', 'reporter:reading'],
  ['guard:stacks', 'librarian:director', 'painter:art', 'reporter:entrance']
];

export function charOf(id: string): Character {
  const found = CHARS.find((c: Character) => c.id === id);
  return found === undefined ? CHARS[0] : found;
}

export function roomName(id: string): string {
  const found = ROOMS.find((r: Room) => r.id === id);
  return found === undefined ? id : found.name;
}

export function evidenceById(id: string): Evidence | undefined {
  for (let i = 0; i < EVIDENCES.length; i++) {
    if (EVIDENCES[i].id === id) {
      return EVIDENCES[i];
    }
  }
  return undefined;
}

export function evidenceName(id: string): string {
  const e = evidenceById(id);
  return e === undefined ? '证物' : e.name;
}

export function talkLine(who: string, slot: number): string {
  const index = ['guard', 'librarian', 'painter', 'reporter'].indexOf(who);
  const lines: string[][] = [
    ['闭馆后我锁了大门，一直守在入口。', '停电时我拿着手电守在入口。', '发现遗体时我才第一次进书库。'],
    ['二十一点我去书库叫馆长，推门就看见他倒了。', '停电时我在图书管理员室。', '账本最后一页是馆长自己撕的。'],
    ['我在画册区临摹，听见书库那边有人争吵。', '停电时我在书库找画册。', '后来有人从后门跑出去。'],
    ['我在阅览区写稿，没看见谁进出书库。', '停电时我听见管理室那边有人吵。', '后来我看见保安从书库回来，手套是湿的。']
  ];
  return index >= 0 ? lines[index][slot] : '';
}

export function claimQuestion(claim: Claim): string {
  const questions: string[] = [
    '21:00 闭馆后，你在哪里？',
    '23:00 停电时，你在哪里？',
    '01:00 发现遗体时，你在做什么？',
    '……你刚才说的，都是真的吗？'
  ];
  if (claim.id === 'g4') {
    return questions[3];
  }
  if (claim.slot >= 0 && claim.slot < 3) {
    return questions[claim.slot];
  }
  return '关于这件事，你知道什么？';
}
