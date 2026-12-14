import { NO_ERRORS_SCHEMA, signal } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter, RouterLink } from '@angular/router';
import { afterEach, describe, expect, it } from 'vitest';
import { bs } from '../../../i18n/bs';
import { en } from '../../../i18n/en';
import { EntitlementService } from '../../core/entitlement.service';
import { PRO_CATEGORIES, nextRotationAt, rotatingFreeCategory, rotatingFreePowerUp } from '../../core/entitlements';
import { LanguageService } from '../../core/language.service';
import { POWER_UP_CATALOG } from '../../core/room.models';
import { HomePage } from './home.page';

describe('HomePage', () => {
  afterEach(() => localStorage.clear());

  it('offers the Play download after the steps and updates it with the language', () => {
    const lang = signal<'en' | 'bs'>('en');
    TestBed.configureTestingModule({
      imports: [HomePage],
      providers: [
        provideRouter([]),
        { provide: LanguageService, useValue: { lang, t: () => lang() === 'bs' ? bs : en } },
        {
          provide: EntitlementService,
          useValue: {
            rotationEndsAt: () => 0,
            freeThisWeek: () => 'technology',
            freePowerUpThisWeek: () => 'fifty_fifty',
          },
        },
      ],
    });
    TestBed.overrideComponent(HomePage, {
      set: { imports: [RouterLink], schemas: [NO_ERRORS_SCHEMA] },
    });

    const fixture = TestBed.createComponent(HomePage);
    fixture.detectChanges();
    const page: HTMLElement = fixture.nativeElement;
    const banner = page.querySelector('section.app-download');
    expect(banner).not.toBeNull();
    expect(page.querySelector('.steps')?.nextElementSibling).toBe(banner);
    expect(banner?.getAttribute('aria-labelledby')).toBe('download-title');
    const badge = banner?.querySelector('a.download-badge');
    const qr = banner?.querySelector('a.download-qr');
    for (const link of [badge, qr]) {
      expect(link?.getAttribute('href')).toBe('https://play.google.com/store/apps/details?id=com.quivro.app');
    }

    for (const locale of ['en', 'bs'] as const) {
      lang.set(locale);
      fixture.detectChanges();
      const strings = locale === 'bs' ? bs : en;
      expect(banner?.querySelector('#download-title')?.textContent?.trim()).toBe(strings.downloadAppTitle);
      expect(banner?.textContent).toContain(strings.downloadAppScan);
      expect(badge?.getAttribute('aria-label')).toBe(strings.downloadAppLinkLabel);
      expect(badge?.querySelector('img')?.getAttribute('src')).toBe(`/brand/google-play-badge-${locale}.png`);
      expect(qr?.querySelector('img')?.getAttribute('alt')).toBe(strings.downloadAppQrAlt);
      expect(qr?.querySelector('img')?.getAttribute('src')).toBe('/brand/google-play-qr.svg');
    }
    fixture.destroy();
  });

  it('follows unread News, stays dismissed this week, and returns next week', () => {
    localStorage.clear();
    const now = Date.UTC(2026, 9, 18, 12);
    const rotationEndsAt = signal(nextRotationAt(now));
    const freeThisWeek = signal(rotatingFreeCategory(now));
    const freePowerUpThisWeek = signal(rotatingFreePowerUp(now));
    TestBed.configureTestingModule({
      imports: [HomePage],
      providers: [
        provideRouter([]),
        { provide: LanguageService, useValue: { lang: () => 'en', t: () => en } },
        { provide: EntitlementService, useValue: { rotationEndsAt, freeThisWeek, freePowerUpThisWeek } },
      ],
    });
    TestBed.overrideComponent(HomePage, {
      set: { imports: [RouterLink], schemas: [NO_ERRORS_SCHEMA] },
    });

    let fixture = TestBed.createComponent(HomePage);
    fixture.detectChanges();
    expect(fixture.nativeElement.querySelector('#news-title')).not.toBeNull();
    expect(fixture.nativeElement.querySelector('.free-week-modal')).toBeNull();

    fixture.nativeElement.querySelector('.pile .x').click();
    fixture.detectChanges();
    expect(fixture.nativeElement.querySelector('#news-title')).toBeNull();
    expect(fixture.nativeElement.querySelector('.free-week-modal')?.getAttribute('aria-label')).toBe(en.weeklyRotation);
    expect(fixture.nativeElement.querySelector('.weekly-lead')?.textContent).toContain(en.freeThisWeek);
    expect(fixture.nativeElement.querySelector('.weekly-items')?.textContent).toContain(en[freeThisWeek()]);
    const power = POWER_UP_CATALOG.find((item) => item.id === freePowerUpThisWeek())!;
    expect(fixture.nativeElement.querySelector('.weekly-items')?.textContent).toContain(en[power.labelKey]);
    expect(fixture.nativeElement.querySelector('.weekly-item .weekly-art img')?.getAttribute('src')).toMatch(/^\/room-icons\/.*\.png$/);
    expect(fixture.nativeElement.querySelector('.weekly-power .weekly-art img')?.getAttribute('src')).toBe(power.icon.en);
    expect(document.activeElement).toBe(fixture.nativeElement.querySelector('.free-week-modal .x'));
    for (const category of PRO_CATEGORIES) {
      freeThisWeek.set(category);
      fixture.detectChanges();
      expect(fixture.nativeElement.querySelector('.weekly-item .weekly-art img')).not.toBeNull();
      expect(fixture.nativeElement.querySelector('.weekly-item')?.style.getPropertyValue('--accent')).toBeTruthy();
    }
    const powerAccents = POWER_UP_CATALOG.map(({ id }) => {
      freePowerUpThisWeek.set(id);
      fixture.detectChanges();
      return fixture.nativeElement.querySelector('.weekly-power')?.style.getPropertyValue('--accent');
    });
    expect(new Set(powerAccents).size).toBe(POWER_UP_CATALOG.length);

    fixture.nativeElement.querySelector('.free-week-modal .done').click();
    fixture.detectChanges();
    expect(localStorage.getItem('quivro.free-week.seen')).toBe(String(rotationEndsAt()));
    expect(fixture.nativeElement.querySelector('.free-week-modal')).toBeNull();
    expect(document.activeElement).toBe(fixture.nativeElement.querySelector('.week-deck'));

    fixture.destroy();
    fixture = TestBed.createComponent(HomePage);
    fixture.detectChanges();
    expect(fixture.nativeElement.querySelector('[role="dialog"]')).toBeNull();

    const nextWeek = now + 7 * 24 * 60 * 60 * 1000;
    rotationEndsAt.set(nextRotationAt(nextWeek));
    freeThisWeek.set(rotatingFreeCategory(nextWeek));
    freePowerUpThisWeek.set(rotatingFreePowerUp(nextWeek));
    fixture.detectChanges();
    expect(fixture.nativeElement.querySelector('.free-week-modal')).not.toBeNull();
    expect(fixture.nativeElement.querySelector('.weekly-items')?.textContent).toContain(en[freeThisWeek()]);
    fixture.destroy();
  });

  it('switches power-up artwork and names with the app language', () => {
    const lang = signal<'en' | 'bs'>('en');
    const freePowerUpThisWeek = signal(POWER_UP_CATALOG[0].id);
    TestBed.configureTestingModule({
      imports: [HomePage],
      providers: [
        provideRouter([]),
        { provide: LanguageService, useValue: { lang, t: () => lang() === 'bs' ? bs : en } },
        { provide: EntitlementService, useValue: {
          rotationEndsAt: () => 1,
          freeThisWeek: () => 'technology',
          freePowerUpThisWeek,
        } },
      ],
    });
    TestBed.overrideComponent(HomePage, {
      set: { imports: [RouterLink], schemas: [NO_ERRORS_SCHEMA] },
    });
    const fixture = TestBed.createComponent(HomePage);
    fixture.detectChanges();
    fixture.componentInstance.index.set(1);
    for (const locale of ['bs', 'en'] as const) {
      lang.set(locale);
      fixture.detectChanges();
      expect(fixture.nativeElement.querySelector('#news-title')?.textContent).toContain(
        locale === 'bs' ? 'Uduplaj' : 'Double It',
      );
      expect(fixture.nativeElement.querySelector('.slab.front img')?.getAttribute('src')).toBe(
        `/room-icons/double_it${locale === 'bs' ? '_bs' : ''}.webp`,
      );
    }
    fixture.componentInstance.closeNews();
    for (const power of POWER_UP_CATALOG) {
      freePowerUpThisWeek.set(power.id);
      for (const locale of ['bs', 'en'] as const) {
        lang.set(locale);
        fixture.detectChanges();
        const rotationBadge = `/brand/rotation_week${locale === 'bs' ? '_bs' : ''}.webp`;
        expect(fixture.nativeElement.querySelector('.week-deck img')?.getAttribute('src')).toBe(rotationBadge);
        expect(fixture.nativeElement.querySelector('.weekly-badge')?.getAttribute('src')).toBe(rotationBadge);
        expect(fixture.nativeElement.querySelector('.weekly-power img')?.getAttribute('src')).toBe(power.icon[locale]);
        expect(fixture.nativeElement.querySelector('.weekly-power strong')?.textContent).toBe((locale === 'bs' ? bs : en)[power.labelKey]);
      }
    }
    fixture.destroy();
  });
});
