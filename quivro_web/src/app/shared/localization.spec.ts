import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { afterEach, describe, expect, it } from 'vitest';
import { AuthService } from '../core/auth.service';
import { EntitlementService } from '../core/entitlement.service';
import { LanguageService } from '../core/language.service';
import { ProfilePage } from '../features/profile/profile.page';
import { Leaderboard } from './leaderboard';
import { UpgradeDialog } from './upgrade-dialog';
import { UpgradeDialogService } from './upgrade-dialog.service';

describe('language-specific UI', () => {
  afterEach(() => localStorage.clear());

  it('localizes wins in both the podium and the ranked list', () => {
    const fixture = TestBed.createComponent(Leaderboard);
    const lang = TestBed.inject(LanguageService);
    fixture.componentRef.setInput('players', [1, 2, 3, 4].map((n) => ({
      id: `${n}`, name: `Player ${n}`, score: 5 - n, avatar: 0, joinedAt: n, wins: n,
    })));
    for (const locale of ['bs', 'en'] as const) {
      lang.setLang(locale);
      fixture.detectChanges();
      const labels = Array.from(fixture.nativeElement.querySelectorAll('.wins'), (el: Element) => el.textContent);
      expect(labels.sort()).toEqual([1, 2, 3, 4].map((n) => `${n}${locale === 'bs' ? 'P' : 'W'}`));
    }
    fixture.destroy();
  });

  it('switches Pro artwork and profile dates with the selected language', () => {
    TestBed.configureTestingModule({
      providers: [
        provideRouter([]),
        { provide: AuthService, useValue: { user: () => null, ready: () => false, uid: () => null } },
        { provide: EntitlementService, useValue: {} },
      ],
    });
    TestBed.inject(UpgradeDialogService).show();
    const fixture = TestBed.createComponent(UpgradeDialog);
    const profile = TestBed.runInInjectionContext(() => new ProfilePage());
    const lang = TestBed.inject(LanguageService);
    for (const locale of ['bs', 'en'] as const) {
      lang.setLang(locale);
      fixture.detectChanges();
      const banner = fixture.nativeElement.querySelector('.banner');
      expect(banner?.getAttribute('src')).toBe(`/brand/pro-spotlight-${locale}.webp`);
      expect(banner?.getAttribute('alt')).toBe(lang.t().upgradeBannerAlt);
      expect(banner?.getAttribute('width')).toBe('800');
      expect(banner?.getAttribute('height')).toBe('267');
      expect(profile.formatDate('2026-01-15T12:00:00Z')).toContain(locale === 'bs' ? 'januar' : 'January');
    }
    fixture.destroy();
  });
});
