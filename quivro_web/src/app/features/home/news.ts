import type { LocalizedString } from '../../../i18n/types';

export interface NewsCard {
  image?: string;
  imageBs?: string;
  accent: string;
  title: LocalizedString;
  body: LocalizedString;
}

export interface NewsDrop {
  id: string;
  cards: NewsCard[];
}

/** Newest first. A new announcement is one object at the top, with a new id. */
export const NEWS: NewsDrop[] = [
  {
    id: 'cartoons-category',
    cards: [
      {
        image: '/room-icons/cartoons.png',
        accent: 'var(--q-teal)',
        title: { en: 'Cartoons are here', bs: 'Crtani su stigli' },
        body: {
          en: 'Enjoy the new Cartoons category. Explore fun questions from the world of animation and relive your childhood.',
          bs: 'Uživajte uz novu kategoriju Crtanih filmova. Upoznajte se sa zanimljivim pitanjima animiranog svijeta i prisjetite se vašeg djetnistva.',
        },
      },
    ],
  },
  {
    id: 'double-it',
    cards: [
      { image: '/room-icons/double_it.webp', imageBs: '/room-icons/double_it_bs.webp', accent: 'var(--q-gold)', title: { en: 'Double It is here', bs: 'Stiglo je pojačanje Uduplaj' }, body: { en: 'Know the next category? Increase the points it’s worth for everyone. Each extra use on the same question adds even more bonus points.', bs: 'Poznaješ oblast sljedećeg pitanja? Povećaj broj bodova koje ono nosi. Svako dodatno korištenje na jednom pitanju dodatno povećava broj bodova.' } },
    ],
  },
  {
    id: 'lock-up',
    cards: [
      { image: '/room-icons/lock_up.webp', imageBs: '/room-icons/lock_up_bs.webp', accent: 'var(--q-pink)', title: { en: 'Lock Up is here', bs: 'Stiglo je pojačanje Zaključaj' }, body: { en: 'Know the answer and want an advantage? Lock yourself and a random opponent out. You stay safe while your opponent loses the chance to answer.', bs: 'Znaš odgovor i želiš prednost? Zaključaj sebe i nasumičnog protivnika iz pitanja. Ti si siguran, dok protivnik gubi mogućnost odgovaranja.' } },
    ],
  },
  {
    id: 'second-chance',
    cards: [
      { image: '/room-icons/second_chance.webp', imageBs: '/room-icons/second_chance_bs.webp', accent: 'var(--q-orange)', title: { en: 'Second Chance is here', bs: 'Stigla je Druga šansa' }, body: { en: 'Know the answer but not completely sure? Take a shot without risking the question. Pick an answer first. if it is wrong, you get one more chance to choose.', bs: 'Nisi potpuno siguran u odgovor? Probaj bez straha da izgubiš bodove. Ako odgovor nije tačan, dobijaš još jednu šansu.' } },
    ],
  },
  {
    id: 'fifty-fifty',
    cards: [
      { image: '/room-icons/fifty_fifty.webp', accent: 'var(--q-cyan)', title: { en: '50/50 is here', bs: '50/50 je stigao' }, body: { en: 'Not sure which answer is right? Narrow down your choices and improve your odds. Two wrong answers disappear, leaving you with two answers to choose from.', bs: 'Nisi siguran koji je odgovor tačan? Suzi izbor i povećaj svoje šanse. Dva pogrešna odgovora nestaju, ostavljajući ti dva odgovora za izbor.' } },
    ],
  },
];

const SEEN_KEY = 'quivro.news.seen';

export function unread<T extends { id: string }>(
  catalog: readonly T[],
  seenIds: readonly string[],
): T[] {
  const seen = new Set(seenIds);
  return catalog.filter((drop) => !seen.has(drop.id));
}

export function readSeen(): string[] {
  try {
    const raw = JSON.parse(localStorage.getItem(SEEN_KEY) ?? '[]');
    return Array.isArray(raw) ? raw.filter((id) => typeof id === 'string') : [];
  } catch {
    return [];
  }
}

/** Remember these drop ids in this browser. Returns the full seen list. */
export function markSeen(ids: readonly string[]): string[] {
  const next = [...new Set([...readSeen(), ...ids])];
  localStorage.setItem(SEEN_KEY, JSON.stringify(next));
  return next;
}
