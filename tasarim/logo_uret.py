"""Uygulama simgesi, açılış ve Play Store görsellerini SVG'den üretir.
Kullanım: pip install cairosvg && python3 tasarim/logo_uret.py"""
import os
import cairosvg

D = os.path.dirname(os.path.abspath(__file__))
K = os.path.join(D, '..')
ZEMIN = '#F7F4EE'
KOYU = '#2F6F68'

KALP = 'M512 382 C430 330 377 284 377 228 C377 186 410 156 450 156 C478 156 500 172 512 194 C524 172 546 156 574 156 C614 156 647 186 647 228 C647 284 594 330 512 382 Z'
BLOKLAR = f'''
<g>
 <rect x="232" y="640" width="270" height="230" rx="48" fill="#5E9E8F"/>
 <rect x="522" y="640" width="270" height="230" rx="48" fill="#6F8FC4"/>
 <rect x="377" y="390" width="270" height="230" rx="48" fill="#E2B65C"/>
 <path d="{KALP}" fill="#D77A6F"/>
</g>'''


def svg(icerik, w=1024, h=1024, zemin=None, rx=0):
    arka = f'<rect width="{w}" height="{h}" rx="{rx}" fill="{zemin}"/>' if zemin else ''
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">{arka}{icerik}</svg>'


def olcekli(icerik, s, dx=0, dy=0):
    return f'<g transform="translate({dx} {dy}) scale({s})">{icerik}</g>'


def png(kod, yol, boyut=None):
    cairosvg.svg2png(bytestring=kod.encode(), write_to=yol, output_width=boyut, output_height=boyut)


def main():
    yaz = lambda ad, kod: open(os.path.join(D, ad), 'w').write(kod)
    yaz('uygulama_simgesi.svg', svg(BLOKLAR, zemin=ZEMIN))
    open(os.path.join(K, 'assets/images/marka/bloklar.svg'), 'w').write(svg(BLOKLAR))
    png(svg(BLOKLAR, zemin=ZEMIN), os.path.join(D, 'uygulama_simgesi.png'), 1024)
    png(svg('', zemin=ZEMIN), os.path.join(D, 'simge_arka_plan.png'), 1024)
    # Uyarlanabilir simgede güvenli alan ortadaki %66'dır.
    png(svg(olcekli(BLOKLAR, .62, 195, 180)), os.path.join(D, 'simge_on_plan.png'), 1024)
    png(svg(BLOKLAR, zemin=ZEMIN, rx=0), os.path.join(D, 'play_simgesi_512.png'), 512)
    png(svg(olcekli(BLOKLAR, .9, 51, 40)), os.path.join(D, 'acilis_logo.png'), 768)
    png(svg(olcekli(BLOKLAR, .6, 205, 195)), os.path.join(D, 'acilis_logo_a12.png'), 960)
    tanitim = svg(
        olcekli(BLOKLAR, .4, 60, 40)
        + f'<text x="470" y="215" font-family="Nunito, sans-serif" font-weight="900" font-size="54" fill="{KOYU}">Hadi Gel</text>'
        + f'<text x="470" y="285" font-family="Nunito, sans-serif" font-weight="900" font-size="54" fill="{KOYU}">Birlikte Oynayalım</text>'
        + '<text x="470" y="345" font-family="Nunito, sans-serif" font-weight="700" font-size="24" fill="#4A5A58">'
        'Özel eğitimde oyun: aileler ve öğretmenler için</text>',
        1024, 500, ZEMIN)
    yaz('play_tanitim_gorseli.svg', tanitim)
    png(tanitim, os.path.join(D, 'play_tanitim_gorseli.png'))


if __name__ == '__main__':
    main()
