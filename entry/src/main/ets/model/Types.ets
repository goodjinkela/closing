export interface Room {
  id: string;
  name: string;
  x: number;
  y: number;
  w: number;
  h: number;
}

export interface Character {
  id: string;
  name: string;
  role: string;
  avatar: Resource;
  portrait: Resource;
  desc: string;
}

export interface Evidence {
  id: string;
  name: string;
  slot: number;
  room: string;
  text: string;
  target: string;
  image: Resource;
}

export interface Claim {
  id: string;
  who: string;
  slot: number;
  room: string;
  text: string;
  tag: string;
  need: string;
  secret: boolean;
}

export interface Ending {
  id: string;
  title: string;
  sub: string;
  text: string;
}

export class Place {
  claimId: string = '';
  slot: number = 0;
  room: string = '';

  constructor(claimId: string, slot: number, room: string) {
    this.claimId = claimId;
    this.slot = slot;
    this.room = room;
  }
}

export interface Conflict {
  id: string;
  title: string;
  detail: string;
  ties: string[];
}

export class GameState {
  slot: number = 0;
  actions: number = 3;
  clues: string[] = [];
  flags: string[] = [];
  talked: string[] = [];
  placed: Place[] = [];
  confronted: string[] = [];
  accused: string = '';
  reason: string = '';
  ending: string = '';

  static empty(): GameState {
    return new GameState();
  }

  static parse(raw: string): GameState {
    const s = new GameState();
    try {
      const obj = JSON.parse(raw) as GameState;
      s.slot = obj.slot ?? 0;
      if (s.slot < 0 || s.slot > 2) {
        s.slot = 0;
      }
      s.actions = obj.actions ?? 3;
      if (s.actions < 0) {
        s.actions = 0;
      }
      if (s.actions > 3) {
        s.actions = 3;
      }
      s.clues = obj.clues ?? [];
      s.flags = obj.flags ?? [];
      s.talked = obj.talked ?? [];
      s.placed = (obj.placed ?? []).map((p: Place) => new Place(p.claimId, p.slot, p.room));
      s.confronted = obj.confronted ?? [];
      s.accused = obj.accused ?? '';
      s.reason = obj.reason ?? '';
      s.ending = obj.ending ?? '';
    } catch (e) {
      return new GameState();
    }
    return s;
  }

  clone(): GameState {
    const s = new GameState();
    s.slot = this.slot;
    s.actions = this.actions;
    s.clues = this.clues.slice();
    s.flags = this.flags.slice();
    s.talked = this.talked.slice();
    s.placed = this.placed.map((p: Place) => new Place(p.claimId, p.slot, p.room));
    s.confronted = this.confronted.slice();
    s.accused = this.accused;
    s.reason = this.reason;
    s.ending = this.ending;
    return s;
  }

  hasClue(id: string): boolean {
    return this.clues.indexOf(id) >= 0;
  }

  hasFlag(id: string): boolean {
    return this.flags.indexOf(id) >= 0;
  }
}
