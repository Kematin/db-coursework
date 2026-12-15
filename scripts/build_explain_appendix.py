"""Collect saved EXPLAIN plans in a separate Markdown and PDF appendix."""
from pathlib import Path
import json
import re
import subprocess
import tempfile

from queries import QUERIES

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs'
EVIDENCE = OUT / 'evidence'

indexes = {
    1: 'ix_pet_active_species_age; pk_pet',
    2: 'pk_pet (отдельный индекс не создан)',
    3: 'ix_pet_active_species_age',
    4: 'ix_pet_active_species_age',
    5: 'ix_pet_account, pk_account, ix_pet_active_species_age',
    6: 'ix_pet_account, pk_account',
    7: 'ix_swipe_pet, pk_pet, pk_account',
    8: 'ix_swipe_pet, pk_pet',
    9: 'uq_swipe_account_pet, ix_swipe_pet, ix_pet_account, pk_account',
    10: 'ix_meeting_pet, pk_pet; GiST-индексы EXCLUDE',
}

blocks = []
markdown = [
    '# Планы EXPLAIN до и после индексов',
    '',
    'База: `r.agishev`. Версия: PostgreSQL 17.12. Для фазы «до» в транзакции удалены '
    'только четыре явных индекса: `ix_pet_account`, `ix_swipe_pet`, '
    '`ix_meeting_pet`, `ix_pet_active_species_age`. Затем транзакция откатана. '
    'Индексы PK, UNIQUE и EXCLUDE сохранены в обеих фазах, поскольку поддерживают '
    'ограничения целостности.',
    '',
    'На учебном объёме из 18–48 строк PostgreSQL часто выбирает Seq Scan. '
    'Разница времени здесь не доказывает ускорение на больших данных.',
    '',
]
blocks += [
    {'kind': 'title', 'text': 'Планы EXPLAIN до и после индексов'},
    {'kind': 'para', 'text': 'База r.agishev · PostgreSQL 17.12'},
    {'kind': 'para', 'text': 'В фазе «до» в транзакции удалены только четыре явных индекса: '
     'ix_pet_account, ix_swipe_pet, ix_meeting_pet, ix_pet_active_species_age. '
     'Индексы PK, UNIQUE и EXCLUDE сохранены. Затем транзакция откатана.'},
    {'kind': 'para', 'text': 'На учебном объёме Seq Scan часто дешевле индексного поиска; '
     'разница времени не доказывает ускорение на больших данных.'},
]


def note(plan):
    time = re.search(r'Execution Time: ([0-9.]+) ms', plan)
    scans = [name for name in ('Index Only Scan', 'Index Scan', 'Bitmap Heap Scan',
                               'Bitmap Index Scan', 'Seq Scan') if name in plan]
    return f"{', '.join(scans) or 'без сканирования'}; {time.group(1) if time else '?'} мс"


for number, (level, question, _) in enumerate(QUERIES, 1):
    stem = f'{number:02}_{level}'
    before = (EVIDENCE / f'{stem}_before.txt').read_text().strip()
    after = (EVIDENCE / f'{stem}_plan.txt').read_text().strip()
    conclusion = f'До: {note(before)}. После: {note(after)}. На малом объёме ускорение не доказано.'
    title = f'Запрос {number:02}. {question}'
    markdown += [f'## {title}', '', f'Индексы: {indexes[number]}.', '',
                 '### До явных индексов', '', '```text', before, '```', '',
                 '### После создания индексов', '', '```text', after, '```', '',
                 f'**Вывод.** {conclusion}', '']
    blocks += [
        {'kind': 'page'}, {'kind': 'h1', 'text': title},
        {'kind': 'para', 'text': 'Индексы: ' + indexes[number] + '.'},
        {'kind': 'h2', 'text': 'До явных индексов'},
        {'kind': 'code', 'text': before},
        {'kind': 'h2', 'text': 'После создания индексов'},
        {'kind': 'code', 'text': after},
        {'kind': 'para', 'text': conclusion},
    ]

(OUT / 'explain-analysis.md').write_text('\n'.join(markdown), encoding='utf-8')
with tempfile.TemporaryDirectory(prefix='purrmatch-explain-') as tmp:
    source = Path(tmp) / 'blocks.json'
    renderer = Path(tmp) / 'render_pdf'
    source.write_text(json.dumps(blocks, ensure_ascii=False))
    subprocess.run(['clang', '-fobjc-arc', '-framework', 'Foundation', '-framework',
                    'AppKit', '-framework', 'CoreGraphics', '-framework', 'CoreText',
                    str(ROOT / 'scripts/render_pdf.m'), '-o', str(renderer)], check=True)
    subprocess.run([str(renderer), str(source), str(OUT / 'explain-analysis.pdf')],
                   check=True)
print(OUT / 'explain-analysis.md')
print(OUT / 'explain-analysis.pdf')
