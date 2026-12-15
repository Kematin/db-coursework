"""Build the coursework PDF in the structure of отчет_пример.docx on macOS."""
from pathlib import Path
import json
import subprocess
import tempfile
import textwrap
from queries import QUERIES

ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / 'docs/evidence'
blocks = []

def add(kind, text='', **extra):
    blocks.append({'kind': kind, 'text': text, **extra})

def code(value):
    lines = []
    for line in value.strip().splitlines():
        lines += textwrap.wrap(line, width=100, replace_whitespace=False,
                               drop_whitespace=False, break_long_words=False,
                               subsequent_indent='    ') or [' ']
    add('code', '\n'.join(lines))

# Титул и содержание повторяют порядок образца, сохраняя реквизиты этой работы.
add('para', '«Санкт-Петербургский государственный университет» (СПбГУ)')
add('para', 'Факультет прикладной математики — процессов управления (ПМ-ПУ)')
add('space', height=95)
add('title', 'КУРСОВАЯ РАБОТА')
add('para', 'по дисциплине «Базы данных»')
add('title', '«База данных сервиса поиска питомцев PurrMatch»')
add('para', 'База данных: r.agishev')
add('space', height=72)
add('para', 'Выполнил: Агишев Рафаэль Ринатович\nГруппа: Б04')
add('para', 'Проверил: Митрофанов Евгений Павлович')
add('space', height=105)
add('para', 'Санкт-Петербург, 2026')
add('page')
add('h1', 'Содержание')
for line in [
    '1. Описание схемы базы данных',
    '    1.1. Предметная область и назначение БД',
    '    1.2. ER-диаграмма',
    '    1.3. Таблицы и ограничения целостности',
    '2. Лёгкие запросы (описание, реализация, оптимизация)',
    '3. Средние запросы (описание, реализация, оптимизация)',
    '4. Сложные запросы (описание и реализация)',
    '5. Проверка и приложение',
]: add('para', line)
add('page')
add('h1', '1. Описание схемы базы данных')
add('h2', '1.1. Предметная область и назначение БД')
add('para', 'PurrMatch помогает находить домашних питомцев по карточкам. Владельцы публикуют объявления, посетители просматривают животных и отмечают понравившихся. Учебная база также хранит записи на знакомство с животными. Пользователи базы — владельцы питомцев и потенциальные хозяева.')
add('para', 'База отвечает на практические вопросы: какие активные кошки подходят по возрасту, как связаться с владельцем, какие карточки получили больше лайков, что показать посетителю из ещё не просмотренного и когда назначена ближайшая встреча.')
add('para', 'Модель охватывает профили, карточки, текущую реакцию пользователя на питомца и встречи. Авторизация, медиа, переписка, платежи и юридическое оформление передачи животного в неё не входят. Таблица meeting — учебное расширение исходного проекта PurrMatch.')
add('h2', '1.2. ER-диаграмма')
add('diagram')
add('h2', '1.3. Таблицы и ограничения целостности')
tables = [
 ('account — пользователи', [
  ('account_id','bigint','PK, IDENTITY','Идентификатор пользователя'),('email','text','NOT NULL, UQ, CK','Уникальный email'),
  ('first_name','text','NOT NULL, CK','Имя'),('last_name','text','CK','Фамилия или NULL'),('bio','text','CK','Описание профиля'),
  ('is_active','boolean','NOT NULL','Доступность профиля'),('created_at','timestamptz','NOT NULL','Время создания')]),
 ('pet — карточки питомцев', [
  ('pet_id','bigint','PK, IDENTITY','Идентификатор карточки'),('account_id','bigint','FK, NOT NULL','Владелец'),
  ('name','text','NOT NULL, CK','Кличка'),('species','text','NOT NULL, CK','Вид животного'),
  ('age_months','smallint','CK','Возраст 0–360 или NULL'),('bio','text','CK','Описание'),
  ('is_active','boolean','NOT NULL','Актуальность'),('created_at','timestamptz','NOT NULL','Время публикации')]),
 ('swipe — реакции', [
  ('swipe_id','bigint','PK, IDENTITY','Идентификатор реакции'),('account_id','bigint','FK, NOT NULL','Автор'),
  ('pet_id','bigint','FK, NOT NULL','Питомец'),('direction','text','NOT NULL, CK','like или dislike'),
  ('created_at','timestamptz','NOT NULL','Время реакции')]),
 ('meeting — встречи', [
  ('meeting_id','bigint','PK, IDENTITY','Идентификатор встречи'),('account_id','bigint','FK, NOT NULL','Посетитель'),
  ('pet_id','bigint','FK, NOT NULL','Питомец'),('period','tstzrange','NOT NULL, CK, EX','Интервал встречи'),
  ('status','text','NOT NULL, CK','Состояние'),('location','text','NOT NULL, CK','Место'),
  ('notes','text','CK','Примечание'),('created_at','timestamptz','NOT NULL','Время создания')]),
]
for name, rows in tables:
    add('h2', 'Таблица ' + name)
    add('table', rows=[['Атрибут','Тип данных','Ограничения','Описание'], *rows])
add('para', 'Связи: account (1) → pet (N); account (M) ↔ pet (N) через swipe; account и pet связаны с meeting. Все внешние ключи имеют явные действия ON DELETE и ON UPDATE. Пары (account_id, pet_id) в swipe уникальны. Два EXCLUDE запрещают пересечение неотменённых встреч по питомцу и посетителю.')
add('para', 'Схема в 3НФ: атрибуты каждой сущности зависят от её ключа; сведения владельца не дублируются в карточке, счётчики лайков вычисляются запросами. Данные содержат 18 пользователей, 24 питомца, 48 реакций и 12 встреч.')
descriptions = {
 1:'Фильтр по виду, активности и включительному интервалу возраста от 0 до 36 месяцев.',
 2:'Пять последних активных карточек по времени публикации с устойчивым порядком по ID.',
 3:'Перечень видов, встречающихся среди активных карточек, без повторов.',
 4:'Подсчёт известных и неизвестных возрастов и среднего по известным значениям.',
 5:'Соединение активных карточек кошек с активными владельцами для получения контакта.',
 6:'Левое соединение сохраняет пользователей без карточек; считаются только активные питомцы.',
 7:'Группировка лайков от активных пользователей и порог HAVING не менее трёх.',
 8:'Оконная функция RANK ранжирует активных питомцев внутри каждого вида.',
 9:'Непросмотренные активные кошки пользователя 11 сортируются по количеству лайков.',
 10:'LATERAL выбирает ближайшую будущую запланированную встречу для каждой активной карточки.'}
indexes = {
 1:'ix_pet_active_species_age; pk_pet.',2:'pk_pet; отдельный индекс для малой таблицы не нужен.',
 3:'ix_pet_active_species_age.',4:'ix_pet_active_species_age.',
 5:'ix_pet_account, pk_account, ix_pet_active_species_age.',6:'ix_pet_account, pk_account.',
 7:'ix_swipe_pet, pk_pet, pk_account.',8:'ix_swipe_pet, pk_pet.',
 9:'uq_swipe_account_pet, ix_swipe_pet, ix_pet_account, pk_account.',
 10:'ix_meeting_pet, pk_pet; GiST-индексы ограничений EXCLUDE.'}
for number, (level, question, sql) in enumerate(QUERIES, 1):
    if number in (1,5,8):
        add('page')
        add('h1', {1:'2. Лёгкие запросы (описание, реализация, оптимизация)',
                   5:'3. Средние запросы (описание, реализация, оптимизация)',
                   8:'4. Сложные запросы (описание и реализация)'}[number])
    stem = f'{number:02}_{level}'
    add('h2', f'Запрос {number}. {question}')
    add('para', 'Описание: ' + descriptions[number])
    code(sql)
    add('para','Результат:')
    code((EVIDENCE / f'{stem}_result.txt').read_text().removeprefix('SET\n'))
    add('para','Индексы схемы, относящиеся к запросу: ' + indexes[number])
    add('para','EXPLAIN (ANALYZE, BUFFERS) до явных индексов:')
    code((EVIDENCE / f'{stem}_before.txt').read_text())
    add('para','EXPLAIN (ANALYZE, BUFFERS) с индексами:')
    code((EVIDENCE / f'{stem}_plan.txt').read_text())
    add('para','Вывод: на малом учебном наборе планировщик часто выбирает Seq Scan. Разница времени не доказывает ускорение; индексы также обслуживают внешние ключи и ограничения.')
add('page')
add('h1','5. Проверка и приложение')
add('para','Схема, данные и проверки ограничений находятся в db/. Десять исполняемых запросов — в queries/. Полный SQL-дамп с созданием и наполнением базы — r.agishev.sql. Запуск проекта: make db, затем make check. Для восстановления дампа в отдельном учебном кластере: make restore.')
add('h2','Версия PostgreSQL и объём данных')
code((EVIDENCE / 'version.txt').read_text())
code((EVIDENCE / 'counts.txt').read_text())
add('h2','Источники')
add('para','Исходный проект PurrMatch: https://github.com/Kematin/purrmatch. Требования: «Курсовая по базам данных — требования 2026» (курсвоая бд.pdf). Репозиторий курсовой: https://github.com/Kematin/db-coursework.')
with tempfile.TemporaryDirectory(prefix='purrmatch-report-') as tmp:
    source = Path(tmp) / 'blocks.json'
    target = Path(tmp) / 'render_pdf'
    source.write_text(json.dumps(blocks, ensure_ascii=False))
    subprocess.run(['clang','-fobjc-arc','-framework','Foundation','-framework','AppKit',
                    '-framework','CoreGraphics','-framework','CoreText',
                    str(ROOT / 'scripts/render_pdf.m'),'-o',str(target)],check=True)
    subprocess.run([str(target),str(source),str(ROOT / 'r.agishev.pdf')],check=True)
print(ROOT / 'r.agishev.pdf')
