#!/bin/sh
# make-page.sh -- wlclass example: page.txt, invented text as a scraper would capture it.
python3 - <<'PY'
import random, hashlib, base64
r = random.Random(612)
uk = ['Привіт усім, хто читає цей форум.', 'Я їжджу до Києва щоп\u2019ятниці, і це дуже довга дорога.',
      'Моя улюблена пісня ґрунтується на старій мелодії.', 'Ми їли вишні та яблука біля річки.',
      'Чи є тут хтось із Львова? Дякую за відповідь.', 'Її собака гавкає на кожного їжака в саду.',
      'Сьогодні сонце світить, і всі гуляють у парку.', 'Ґанок нашої хати потребує нової фарби.']
en = ['Thanks for the reply, see you next week.', 'The weather in Kyiv was great this summer.',
      'Posted from my phone, sorry for typos.']
junk = ['<div class="post">', '</div>', '&#1055;&#1088;&#1080;&#1074;&#1110;&#1090;', '&nbsp;&nbsp;', '<br/>']
out = []
for i in range(300):
    x = r.random()
    if x < 0.65: out.append(r.choice(uk))
    elif x < 0.8: out.append(r.choice(en))
    elif x < 0.92: out.append(r.choice(junk))
    elif x < 0.96: out.append('sid=' + hashlib.md5(str(i).encode()).hexdigest())
    else: out.append(base64.b64encode(hashlib.sha1(str(i).encode()).digest()).decode())
open('page.txt', 'w').write('\n'.join(out) + '\n')
PY
