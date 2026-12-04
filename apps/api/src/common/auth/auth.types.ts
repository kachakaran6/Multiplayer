export type ActorType = 'user' | 'guest';

export interface SessionActor {
  actorType: ActorType;
  id: string;
  displayName: string;
  avatarKey: string;
  email?: string;
}

export interface JwtAccessPayload {
  sub: string;
  actorType: ActorType;
  jti?: string;
}
