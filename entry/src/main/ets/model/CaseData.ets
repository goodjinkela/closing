import { Character, Claim, Ending, Evidence, Room } from './Types';

export const SLOT_NAMES: string[] = ['21:00 · 闭馆', '23:00 · 停电', '01:00 · 发现'];

export const ROOMS: Room[] = [
  { id: 'entrance', name: '入口', x: 41, y: 78, w: 20, h: 12 },
  { id: 'reading', name: '阅览区', x: 24, y: 26, w: 36, h: 40 },
  { id: 'stacks', name: '书库', x: 74, y: 24, w: 20, h: 42 },
  { id: 'office', name: '管理员室', x: 33, y: 57, w: 13, h: 22 },
  { id: 'stairs', name: '楼梯', x: 73, y: 18, w: 12, h: 15 },
  { id: 'art', name: '画册区', x: 11, y: 26, w: 9, h: 42 }
];

export const CHARS: Character[] = [
  {
    id: 'guard', name: '保安', role: '今晚值班的人',
    avatar: $r('app.media.av_guard'), portrait: $r('app.media.pt_guard'),
    desc: '巡逻、锁门、看监控。他说今晚什么都没发生。'
  },
  {
    id: 'librarian', name: '图书管理员', role: '报案人',
    avatar: $r('app.media.av_librarian'), portrait: $r('app.media.pt_librarian'),
    desc: '闭馆后留下对账，凌晨一点回到管理室。'
  },
  {
    id: 'painter', name: '画家', role: '来查画册的人',
    avatar: $r('app.media.av_painter'), portrait: $r('app.media.pt_painter'),
    desc: '在画册区待了一整晚，说停电时在书库找书。'
  },
  {
    id: 'reporter', name: '记者', role: '不请自来',
    avatar: $r('app.media.av_reporter'), portrait: $r('app.media.pt_reporter'),
    desc: '说在写稿，可他的笔一次也没动过。'
  },
  {
    id: 'angel', name: '天使', role: '台阶上的人',
    avatar: $r('app.media.av_angel'), portrait: $r('app.media.pt_angel'),
    desc: '没人请她来。她只在楼梯间出现。'
  }
];

// 每个时段，谁在场
export const PRESENCE: string[][] = [
  ['guard', 'librarian', 'painter', 'angel'],
  ['guard', 'librarian', 'painter', 'reporter'],
  ['guard', 'librarian', 'painter', 'reporter']
];

export const EVIDENCES: Evidence[] = [
  {
    id: 'e_door', name: '后门锁扣', slot: 0, room: 'entrance',
    text: '后门的锁扣被人撬过，留着一道新痕。', target: ''
  },
  {
    id: 'e_torch', name: '手电', slot: 1, room: 'stacks',
    text: '手电落在书架后，灯还亮着。灯罩上有编号：值勤 03。', target: 'guard'
  },
  {
    id: 'e_sheet', name: '巡逻表', slot: 1, room: 'entrance',
    text: '23:05 那一栏的字迹比别行新，墨还没干透。', target: 'guard'
  },
  {
    id: 'e_cctv', name: '监控主机', slot: 1, room: 'office',
    text: '23:00 到 23:12，书库那一路的画面全是黑的。', target: ''
  },
  {
    id: 'e_ledger', name: '账本', slot: 2, room: 'office',
    text: '账本最后一页被撕掉了，只剩下毛边。', target: ''
  }
];

export const CLAIMS: Claim[] = [
  {
    id: 'g1', who: 'guard', slot: 0, room: 'entrance',
    text: '二十一点闭馆，我锁了大门，之后一直守在入口。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'l1', who: 'librarian', slot: 0, room: 'office',
    text: '二十一点我和馆长在管理室对账，他让我先回去。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'p1', who: 'painter', slot: 0, room: 'art',
    text: '闭馆前我在画册区临摹，二十一点二十才收东西。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'a1', who: 'angel', slot: 0, room: 'stairs',
    text: '二十一点零五，我在楼梯间抽烟，看见后门虚掩着。',
    tag: '可疑', need: '', secret: false
  },
  {
    id: 'g2', who: 'guard', slot: 1, room: 'entrance',
    text: '二十三点停电，我拿手电巡了一圈，没进书库。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'l2', who: 'librarian', slot: 1, room: 'office',
    text: '二十三点馆长还在管理室，他说要再核一遍账。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'p2', who: 'painter', slot: 1, room: 'stacks',
    text: '停电时我在书库找画册，看见一道手电光从书架后扫过。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'r1', who: 'reporter', slot: 1, room: 'reading',
    text: '我在阅览区写稿，听见管理室那边有人争吵。',
    tag: '目击', need: '', secret: false
  },
  {
    id: 'g3', who: 'guard', slot: 2, room: 'stacks',
    text: '一点我冲进书库，人已经倒了，我没动现场。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'l3', who: 'librarian', slot: 2, room: 'office',
    text: '一点我回来取东西，馆长倒在书架旁。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'r2', who: 'reporter', slot: 2, room: 'reading',
    text: '一点我还在阅览区，听见管理员喊人。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'p3', who: 'painter', slot: 2, room: 'art',
    text: '一点我在画册区收东西，什么也没听见。',
    tag: '时间线', need: '', secret: false
  },
  {
    id: 'g4', who: 'guard', slot: 1, room: 'stacks',
    text: '……好吧，二十三点我确实进过书库。我看见他倒在书架后。',
    tag: '改口', need: 'confront:x_torch', secret: true
  },
  {
    id: 'a2', who: 'angel', slot: 2, room: 'stairs',
    text: '一点我从楼梯下来，看见保安从书库出来，手是湿的。',
    tag: '关键', need: 'clue:e_cctv', secret: true
  }
];

export const ENDINGS: Ending[] = [
  {
    id: 'truth', title: '真相', sub: '监控的十二分钟',
    text: '你把手电、巡逻表和监控空档摆在一起。保安的巡逻表是后来补的——二十三点的十二分钟里，他不在入口，在书库。'
  },
  {
    id: 'lucky', title: '侥幸', sub: '抓对了人，说错了话',
    text: '你指对了人，却拿不出站得住的理由。案子以另一种方式结了，卷宗上写着「证据不足，另行调查」。'
  },
  {
    id: 'wrong', title: '错抓', sub: '有人在替你关门',
    text: '你指错了人。天亮之前，真正的凶手把最后一点痕迹也擦干净了。'
  },
  {
    id: 'silence', title: '灭口', sub: '你问了不该问的',
    text: '你指认了那只眼睛。它没有回答，只是把这一夜的监控全部覆盖了。'
  }
];

export const KILLER = 'guard';


// 每个时段，每个人在哪
export const WHERE: string[][] = [
  ['guard:entrance', 'librarian:office', 'painter:art', 'angel:stairs'],
  ['guard:entrance', 'librarian:office', 'painter:stacks', 'reporter:reading'],
  ['guard:stacks', 'librarian:office', 'painter:art', 'reporter:reading']
];

const CHAR_ORDER: string[] = ['guard', 'librarian', 'painter', 'reporter', 'angel'];

const TALK_LINES: string[][] = [
  [
    '闭馆时间到了。请回吧。',
    '停电而已，我巡过了，什么事也没有。',
    '一点钟？我听见管理员在喊，跑过去人就倒了。'
  ],
  [
    '馆长在里头对账，他说谁也别打扰。',
    '账目不对，他要再核一遍。我劝过他早点走。',
    '我回来取钥匙，门一开……他就倒在那儿。'
  ],
  [
    '我来查一本画册，闭馆前就在这儿了。',
    '停电的时候我在书库，看见一道光扫过去。',
    '一点我在画册区收东西，什么都没听见。'
  ],
  [
    '我？我在写稿。这附近不是出了事吗。',
    '阅览区很静。管理室那边有人在吵。',
    '我一直在阅览区，直到管理员喊人。'
  ],
  [
    '我在楼梯间，看门的人进进出出。',
    '后门一直虚掩着。你信不信，随你。',
    '一点我从楼梯下来，看见保安从书库出来。'
  ]
];

export function charOf(id: string): Character {
  const found = CHARS.find((c: Character) => c.id === id);
  return found === undefined ? CHARS[0] : found;
}

export function roomName(id: string): string {
  const found = ROOMS.find((r: Room) => r.id === id);
  return found === undefined ? id : found.name;
}

export function talkLine(who: string, slot: number): string {
  const index = CHAR_ORDER.indexOf(who);
  if (index < 0) {
    return '';
  }
  const lines = TALK_LINES[index];
  return slot >= 0 && slot < lines.length ? lines[slot] : lines[0];
}