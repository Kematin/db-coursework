# Планы EXPLAIN до и после индексов

База: `r.agishev`. Версия: PostgreSQL 17.12. Для фазы «до» в транзакции удалены только четыре явных индекса: `ix_pet_account`, `ix_swipe_pet`, `ix_meeting_pet`, `ix_pet_active_species_age`. Затем транзакция откатана. Индексы PK, UNIQUE и EXCLUDE сохранены в обеих фазах, поскольку поддерживают ограничения целостности.

На учебном объёме из 18–48 строк PostgreSQL часто выбирает Seq Scan. Разница времени здесь не доказывает ускорение на больших данных.

## Запрос 01. Какие активные кошки имеют известный возраст от 0 до 36 месяцев? Границы включены.

Индексы: ix_pet_active_species_age; pk_pet.

### До явных индексов

```text
BEGIN
DROP INDEX
                                              QUERY PLAN                                              
------------------------------------------------------------------------------------------------------
 Sort  (cost=1.46..1.47 rows=4 width=16) (actual time=0.034..0.035 rows=10 loops=1)
   Sort Key: age_months, pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=7
   ->  Seq Scan on pet  (cost=0.00..1.42 rows=4 width=16) (actual time=0.010..0.012 rows=10 loops=1)
         Filter: (is_active AND (age_months >= 0) AND (age_months <= 36) AND (species = 'cat'::text))
         Rows Removed by Filter: 14
         Buffers: shared hit=1
 Planning:
   Buffers: shared hit=102
 Planning Time: 0.426 ms
 Execution Time: 0.089 ms
(12 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                              
------------------------------------------------------------------------------------------------------
 Sort  (cost=1.46..1.47 rows=4 width=16) (actual time=0.029..0.030 rows=10 loops=1)
   Sort Key: age_months, pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=7
   ->  Seq Scan on pet  (cost=0.00..1.42 rows=4 width=16) (actual time=0.008..0.011 rows=10 loops=1)
         Filter: (is_active AND (age_months >= 0) AND (age_months <= 36) AND (species = 'cat'::text))
         Rows Removed by Filter: 14
         Buffers: shared hit=1
 Planning:
   Buffers: shared hit=148
 Planning Time: 0.478 ms
 Execution Time: 0.073 ms
(12 rows)
```

**Вывод.** До: Seq Scan; 0.089 мс. После: Seq Scan; 0.073 мс. На малом объёме ускорение не доказано.

## Запрос 02. Какие пять активных карточек опубликованы последними?

Индексы: pk_pet (отдельный индекс не создан).

### До явных индексов

```text
BEGIN
DROP INDEX
                                                 QUERY PLAN                                                 
------------------------------------------------------------------------------------------------------------
 Limit  (cost=1.61..1.62 rows=5 width=26) (actual time=0.048..0.049 rows=5 loops=1)
   Buffers: shared hit=7
   ->  Sort  (cost=1.61..1.66 rows=22 width=26) (actual time=0.047..0.048 rows=5 loops=1)
         Sort Key: created_at DESC, pet_id DESC
         Sort Method: top-N heapsort  Memory: 25kB
         Buffers: shared hit=7
         ->  Seq Scan on pet  (cost=0.00..1.24 rows=22 width=26) (actual time=0.007..0.011 rows=22 loops=1)
               Filter: is_active
               Rows Removed by Filter: 2
               Buffers: shared hit=1
 Planning:
   Buffers: shared hit=92
 Planning Time: 0.338 ms
 Execution Time: 0.087 ms
(14 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                 
------------------------------------------------------------------------------------------------------------
 Limit  (cost=1.61..1.62 rows=5 width=26) (actual time=0.043..0.044 rows=5 loops=1)
   Buffers: shared hit=7
   ->  Sort  (cost=1.61..1.66 rows=22 width=26) (actual time=0.042..0.043 rows=5 loops=1)
         Sort Key: created_at DESC, pet_id DESC
         Sort Method: top-N heapsort  Memory: 25kB
         Buffers: shared hit=7
         ->  Seq Scan on pet  (cost=0.00..1.24 rows=22 width=26) (actual time=0.006..0.009 rows=22 loops=1)
               Filter: is_active
               Rows Removed by Filter: 2
               Buffers: shared hit=1
 Planning:
   Buffers: shared hit=147
 Planning Time: 0.469 ms
 Execution Time: 0.095 ms
(14 rows)
```

**Вывод.** До: Seq Scan; 0.087 мс. После: Seq Scan; 0.095 мс. На малом объёме ускорение не доказано.

## Запрос 03. Какие виды животных представлены среди активных карточек?

Индексы: ix_pet_active_species_age.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                QUERY PLAN                                                 
-----------------------------------------------------------------------------------------------------------
 Sort  (cost=1.35..1.36 rows=3 width=4) (actual time=0.051..0.052 rows=3 loops=1)
   Sort Key: species
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=4
   ->  HashAggregate  (cost=1.29..1.32 rows=3 width=4) (actual time=0.013..0.013 rows=3 loops=1)
         Group Key: species
         Batches: 1  Memory Usage: 24kB
         Buffers: shared hit=1
         ->  Seq Scan on pet  (cost=0.00..1.24 rows=22 width=4) (actual time=0.004..0.006 rows=22 loops=1)
               Filter: is_active
               Rows Removed by Filter: 2
               Buffers: shared hit=1
 Planning:
   Buffers: shared hit=83
 Planning Time: 0.334 ms
 Execution Time: 0.122 ms
(16 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                 
-----------------------------------------------------------------------------------------------------------
 Sort  (cost=1.35..1.36 rows=3 width=4) (actual time=0.055..0.055 rows=3 loops=1)
   Sort Key: species
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=4
   ->  HashAggregate  (cost=1.29..1.32 rows=3 width=4) (actual time=0.014..0.014 rows=3 loops=1)
         Group Key: species
         Batches: 1  Memory Usage: 24kB
         Buffers: shared hit=1
         ->  Seq Scan on pet  (cost=0.00..1.24 rows=22 width=4) (actual time=0.004..0.007 rows=22 loops=1)
               Filter: is_active
               Rows Removed by Filter: 2
               Buffers: shared hit=1
 Planning:
   Buffers: shared hit=132
 Planning Time: 0.418 ms
 Execution Time: 0.126 ms
(16 rows)
```

**Вывод.** До: Seq Scan; 0.122 мс. После: Seq Scan; 0.126 мс. На малом объёме ускорение не доказано.

## Запрос 04. Сколько активных карточек имеют известный и неизвестный возраст? Нулевой возраст считается известным.

Индексы: ix_pet_active_species_age.

### До явных индексов

```text
BEGIN
DROP INDEX
                                             QUERY PLAN                                              
-----------------------------------------------------------------------------------------------------
 Aggregate  (cost=1.41..1.42 rows=1 width=56) (actual time=0.028..0.028 rows=1 loops=1)
   Buffers: shared hit=1
   ->  Seq Scan on pet  (cost=0.00..1.24 rows=22 width=2) (actual time=0.005..0.008 rows=22 loops=1)
         Filter: is_active
         Rows Removed by Filter: 2
         Buffers: shared hit=1
 Planning:
   Buffers: shared hit=71
 Planning Time: 0.299 ms
 Execution Time: 0.118 ms
(10 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                              
-----------------------------------------------------------------------------------------------------
 Aggregate  (cost=1.41..1.42 rows=1 width=56) (actual time=0.027..0.028 rows=1 loops=1)
   Buffers: shared hit=1
   ->  Seq Scan on pet  (cost=0.00..1.24 rows=22 width=2) (actual time=0.006..0.008 rows=22 loops=1)
         Filter: is_active
         Rows Removed by Filter: 2
         Buffers: shared hit=1
 Planning:
   Buffers: shared hit=118
 Planning Time: 0.448 ms
 Execution Time: 0.090 ms
(10 rows)
```

**Вывод.** До: Seq Scan; 0.118 мс. После: Seq Scan; 0.090 мс. На малом объёме ускорение не доказано.

## Запрос 05. Как связаться с владельцами активных кошек? Вывести карточку и email владельца.

Индексы: ix_pet_account, pk_account, ix_pet_active_species_age.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                       QUERY PLAN                                                       
------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=2.90..2.92 rows=10 width=43) (actual time=0.049..0.050 rows=12 loops=1)
   Sort Key: p.pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=5
   ->  Hash Join  (cost=1.39..2.73 rows=10 width=43) (actual time=0.025..0.029 rows=12 loops=1)
         Hash Cond: (p.account_id = a.account_id)
         Buffers: shared hit=2
         ->  Seq Scan on pet p  (cost=0.00..1.30 rows=11 width=22) (actual time=0.005..0.007 rows=12 loops=1)
               Filter: (is_active AND (species = 'cat'::text))
               Rows Removed by Filter: 12
               Buffers: shared hit=1
         ->  Hash  (cost=1.18..1.18 rows=17 width=37) (actual time=0.008..0.009 rows=17 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 10kB
               Buffers: shared hit=1
               ->  Seq Scan on account a  (cost=0.00..1.18 rows=17 width=37) (actual time=0.001..0.003 rows=17 loops=1)
                     Filter: is_active
                     Rows Removed by Filter: 1
                     Buffers: shared hit=1
 Planning:
   Buffers: shared hit=151
 Planning Time: 0.505 ms
 Execution Time: 0.102 ms
(22 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                       
------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=2.90..2.92 rows=10 width=43) (actual time=0.045..0.046 rows=12 loops=1)
   Sort Key: p.pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=5
   ->  Hash Join  (cost=1.39..2.73 rows=10 width=43) (actual time=0.024..0.028 rows=12 loops=1)
         Hash Cond: (p.account_id = a.account_id)
         Buffers: shared hit=2
         ->  Seq Scan on pet p  (cost=0.00..1.30 rows=11 width=22) (actual time=0.004..0.006 rows=12 loops=1)
               Filter: (is_active AND (species = 'cat'::text))
               Rows Removed by Filter: 12
               Buffers: shared hit=1
         ->  Hash  (cost=1.18..1.18 rows=17 width=37) (actual time=0.009..0.009 rows=17 loops=1)
               Buckets: 1024  Batches: 1  Memory Usage: 10kB
               Buffers: shared hit=1
               ->  Seq Scan on account a  (cost=0.00..1.18 rows=17 width=37) (actual time=0.002..0.003 rows=17 loops=1)
                     Filter: is_active
                     Rows Removed by Filter: 1
                     Buffers: shared hit=1
 Planning:
   Buffers: shared hit=203
 Planning Time: 0.516 ms
 Execution Time: 0.099 ms
(22 rows)
```

**Вывод.** До: Seq Scan; 0.102 мс. После: Seq Scan; 0.099 мс. На малом объёме ускорение не доказано.

## Запрос 06. Сколько активных карточек у каждого пользователя, включая пользователей без карточек?

Индексы: ix_pet_account, pk_account.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                          QUERY PLAN                                                          
------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=3.38..3.42 rows=18 width=25) (actual time=0.059..0.061 rows=18 loops=1)
   Sort Key: (count(p.pet_id)) DESC, a.account_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=5
   ->  HashAggregate  (cost=2.82..3.00 rows=18 width=25) (actual time=0.037..0.040 rows=18 loops=1)
         Group Key: a.account_id
         Batches: 1  Memory Usage: 24kB
         Buffers: shared hit=2
         ->  Hash Right Join  (cost=1.41..2.71 rows=22 width=25) (actual time=0.021..0.029 rows=30 loops=1)
               Hash Cond: (p.account_id = a.account_id)
               Buffers: shared hit=2
               ->  Seq Scan on pet p  (cost=0.00..1.24 rows=22 width=16) (actual time=0.002..0.004 rows=22 loops=1)
                     Filter: is_active
                     Rows Removed by Filter: 2
                     Buffers: shared hit=1
               ->  Hash  (cost=1.18..1.18 rows=18 width=17) (actual time=0.010..0.010 rows=18 loops=1)
                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                     Buffers: shared hit=1
                     ->  Seq Scan on account a  (cost=0.00..1.18 rows=18 width=17) (actual time=0.003..0.004 rows=18 loops=1)
                           Buffers: shared hit=1
 Planning:
   Buffers: shared hit=148
 Planning Time: 0.408 ms
 Execution Time: 0.140 ms
(24 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                          
------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=3.38..3.42 rows=18 width=25) (actual time=0.077..0.078 rows=18 loops=1)
   Sort Key: (count(p.pet_id)) DESC, a.account_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=5
   ->  HashAggregate  (cost=2.82..3.00 rows=18 width=25) (actual time=0.039..0.042 rows=18 loops=1)
         Group Key: a.account_id
         Batches: 1  Memory Usage: 24kB
         Buffers: shared hit=2
         ->  Hash Right Join  (cost=1.41..2.71 rows=22 width=25) (actual time=0.026..0.033 rows=30 loops=1)
               Hash Cond: (p.account_id = a.account_id)
               Buffers: shared hit=2
               ->  Seq Scan on pet p  (cost=0.00..1.24 rows=22 width=16) (actual time=0.003..0.005 rows=22 loops=1)
                     Filter: is_active
                     Rows Removed by Filter: 2
                     Buffers: shared hit=1
               ->  Hash  (cost=1.18..1.18 rows=18 width=17) (actual time=0.011..0.011 rows=18 loops=1)
                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                     Buffers: shared hit=1
                     ->  Seq Scan on account a  (cost=0.00..1.18 rows=18 width=17) (actual time=0.005..0.006 rows=18 loops=1)
                           Buffers: shared hit=1
 Planning:
   Buffers: shared hit=191
 Planning Time: 0.651 ms
 Execution Time: 0.183 ms
(24 rows)
```

**Вывод.** До: Seq Scan; 0.140 мс. После: Seq Scan; 0.183 мс. На малом объёме ускорение не доказано.

## Запрос 07. Какие питомцы получили минимум три лайка от активных пользователей?

Индексы: ix_swipe_pet, pk_pet, pk_account.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                            QUERY PLAN                                                             
-----------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=5.34..5.36 rows=8 width=22) (actual time=0.129..0.130 rows=10 loops=1)
   Sort Key: (count(s.swipe_id)) DESC, p.pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=6
   ->  HashAggregate  (cost=4.92..5.22 rows=8 width=22) (actual time=0.083..0.086 rows=10 loops=1)
         Group Key: p.pet_id
         Filter: (count(s.swipe_id) >= 3)
         Batches: 1  Memory Usage: 24kB
         Rows Removed by Filter: 2
         Buffers: shared hit=3
         ->  Hash Join  (cost=2.93..4.75 rows=34 width=22) (actual time=0.063..0.074 rows=36 loops=1)
               Hash Cond: (s.pet_id = p.pet_id)
               Buffers: shared hit=3
               ->  Hash Join  (cost=1.39..3.11 rows=34 width=16) (actual time=0.032..0.040 rows=36 loops=1)
                     Hash Cond: (s.account_id = a.account_id)
                     Buffers: shared hit=2
                     ->  Seq Scan on swipe s  (cost=0.00..1.60 rows=36 width=24) (actual time=0.005..0.008 rows=36 loops=1)
                           Filter: (direction = 'like'::text)
                           Rows Removed by Filter: 12
                           Buffers: shared hit=1
                     ->  Hash  (cost=1.18..1.18 rows=17 width=8) (actual time=0.015..0.015 rows=17 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 9kB
                           Buffers: shared hit=1
                           ->  Seq Scan on account a  (cost=0.00..1.18 rows=17 width=8) (actual time=0.004..0.006 rows=17 loops=1)
                                 Filter: is_active
                                 Rows Removed by Filter: 1
                                 Buffers: shared hit=1
               ->  Hash  (cost=1.24..1.24 rows=24 width=14) (actual time=0.015..0.015 rows=24 loops=1)
                     Buckets: 1024  Batches: 1  Memory Usage: 10kB
                     Buffers: shared hit=1
                     ->  Seq Scan on pet p  (cost=0.00..1.24 rows=24 width=14) (actual time=0.008..0.009 rows=24 loops=1)
                           Buffers: shared hit=1
 Planning:
   Buffers: shared hit=191
 Planning Time: 1.121 ms
 Execution Time: 0.285 ms
(36 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                             
-----------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=5.34..5.36 rows=8 width=22) (actual time=0.093..0.095 rows=10 loops=1)
   Sort Key: (count(s.swipe_id)) DESC, p.pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=6
   ->  HashAggregate  (cost=4.92..5.22 rows=8 width=22) (actual time=0.072..0.074 rows=10 loops=1)
         Group Key: p.pet_id
         Filter: (count(s.swipe_id) >= 3)
         Batches: 1  Memory Usage: 24kB
         Rows Removed by Filter: 2
         Buffers: shared hit=3
         ->  Hash Join  (cost=2.93..4.75 rows=34 width=22) (actual time=0.053..0.065 rows=36 loops=1)
               Hash Cond: (s.pet_id = p.pet_id)
               Buffers: shared hit=3
               ->  Hash Join  (cost=1.39..3.11 rows=34 width=16) (actual time=0.028..0.035 rows=36 loops=1)
                     Hash Cond: (s.account_id = a.account_id)
                     Buffers: shared hit=2
                     ->  Seq Scan on swipe s  (cost=0.00..1.60 rows=36 width=24) (actual time=0.003..0.006 rows=36 loops=1)
                           Filter: (direction = 'like'::text)
                           Rows Removed by Filter: 12
                           Buffers: shared hit=1
                     ->  Hash  (cost=1.18..1.18 rows=17 width=8) (actual time=0.012..0.012 rows=17 loops=1)
                           Buckets: 1024  Batches: 1  Memory Usage: 9kB
                           Buffers: shared hit=1
                           ->  Seq Scan on account a  (cost=0.00..1.18 rows=17 width=8) (actual time=0.007..0.009 rows=17 loops=1)
                                 Filter: is_active
                                 Rows Removed by Filter: 1
                                 Buffers: shared hit=1
               ->  Hash  (cost=1.24..1.24 rows=24 width=14) (actual time=0.012..0.012 rows=24 loops=1)
                     Buckets: 1024  Batches: 1  Memory Usage: 10kB
                     Buffers: shared hit=1
                     ->  Seq Scan on pet p  (cost=0.00..1.24 rows=24 width=14) (actual time=0.005..0.007 rows=24 loops=1)
                           Buffers: shared hit=1
 Planning:
   Buffers: shared hit=243
 Planning Time: 0.734 ms
 Execution Time: 0.209 ms
(36 rows)
```

**Вывод.** До: Seq Scan; 0.285 мс. После: Seq Scan; 0.209 мс. На малом объёме ускорение не доказано.

## Запрос 08. Каков рейтинг активных питомцев по лайкам внутри вида? Равное число лайков даёт одинаковое место; включить карточки без свайпов.

Индексы: ix_swipe_pet, pk_pet.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                                 QUERY PLAN                                                                 
--------------------------------------------------------------------------------------------------------------------------------------------
 Incremental Sort  (cost=4.21..5.61 rows=22 width=34) (actual time=0.139..0.140 rows=22 loops=1)
   Sort Key: popularity.species, (rank() OVER (?)), popularity.pet_id
   Presorted Key: popularity.species
   Full-sort Groups: 1  Sort Method: quicksort  Average Memory: 26kB  Peak Memory: 26kB
   Buffers: shared hit=8
   ->  WindowAgg  (cost=4.18..4.62 rows=22 width=34) (actual time=0.110..0.118 rows=22 loops=1)
         Buffers: shared hit=2
         ->  Sort  (cost=4.18..4.24 rows=22 width=26) (actual time=0.105..0.107 rows=22 loops=1)
               Sort Key: popularity.species, popularity.likes DESC
               Sort Method: quicksort  Memory: 26kB
               Buffers: shared hit=2
               ->  Subquery Scan on popularity  (cost=3.47..3.69 rows=22 width=26) (actual time=0.059..0.063 rows=22 loops=1)
                     Buffers: shared hit=2
                     ->  HashAggregate  (cost=3.47..3.69 rows=22 width=26) (actual time=0.058..0.061 rows=22 loops=1)
                           Group Key: p.pet_id
                           Batches: 1  Memory Usage: 24kB
                           Buffers: shared hit=2
                           ->  Hash Right Join  (cost=1.51..3.14 rows=44 width=31) (actual time=0.038..0.048 rows=58 loops=1)
                                 Hash Cond: (s.pet_id = p.pet_id)
                                 Buffers: shared hit=2
                                 ->  Seq Scan on swipe s  (cost=0.00..1.48 rows=48 width=21) (actual time=0.004..0.006 rows=48 loops=1)
                                       Buffers: shared hit=1
                                 ->  Hash  (cost=1.24..1.24 rows=22 width=18) (actual time=0.014..0.014 rows=22 loops=1)
                                       Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                       Buffers: shared hit=1
                                       ->  Seq Scan on pet p  (cost=0.00..1.24 rows=22 width=18) (actual time=0.005..0.008 rows=22 loops=1)
                                             Filter: is_active
                                             Rows Removed by Filter: 2
                                             Buffers: shared hit=1
 Planning:
   Buffers: shared hit=164
 Planning Time: 0.443 ms
 Execution Time: 0.234 ms
(33 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                                 
--------------------------------------------------------------------------------------------------------------------------------------------
 Incremental Sort  (cost=4.21..5.61 rows=22 width=34) (actual time=0.114..0.116 rows=22 loops=1)
   Sort Key: popularity.species, (rank() OVER (?)), popularity.pet_id
   Presorted Key: popularity.species
   Full-sort Groups: 1  Sort Method: quicksort  Average Memory: 26kB  Peak Memory: 26kB
   Buffers: shared hit=8
   ->  WindowAgg  (cost=4.18..4.62 rows=22 width=34) (actual time=0.085..0.093 rows=22 loops=1)
         Buffers: shared hit=2
         ->  Sort  (cost=4.18..4.24 rows=22 width=26) (actual time=0.082..0.083 rows=22 loops=1)
               Sort Key: popularity.species, popularity.likes DESC
               Sort Method: quicksort  Memory: 26kB
               Buffers: shared hit=2
               ->  Subquery Scan on popularity  (cost=3.47..3.69 rows=22 width=26) (actual time=0.044..0.048 rows=22 loops=1)
                     Buffers: shared hit=2
                     ->  HashAggregate  (cost=3.47..3.69 rows=22 width=26) (actual time=0.044..0.046 rows=22 loops=1)
                           Group Key: p.pet_id
                           Batches: 1  Memory Usage: 24kB
                           Buffers: shared hit=2
                           ->  Hash Right Join  (cost=1.51..3.14 rows=44 width=31) (actual time=0.025..0.035 rows=58 loops=1)
                                 Hash Cond: (s.pet_id = p.pet_id)
                                 Buffers: shared hit=2
                                 ->  Seq Scan on swipe s  (cost=0.00..1.48 rows=48 width=21) (actual time=0.002..0.003 rows=48 loops=1)
                                       Buffers: shared hit=1
                                 ->  Hash  (cost=1.24..1.24 rows=22 width=18) (actual time=0.011..0.011 rows=22 loops=1)
                                       Buckets: 1024  Batches: 1  Memory Usage: 10kB
                                       Buffers: shared hit=1
                                       ->  Seq Scan on pet p  (cost=0.00..1.24 rows=22 width=18) (actual time=0.004..0.007 rows=22 loops=1)
                                             Filter: is_active
                                             Rows Removed by Filter: 2
                                             Buffers: shared hit=1
 Planning:
   Buffers: shared hit=216
 Planning Time: 0.535 ms
 Execution Time: 0.200 ms
(33 rows)
```

**Вывод.** До: Seq Scan; 0.234 мс. После: Seq Scan; 0.200 мс. На малом объёме ускорение не доказано.

## Запрос 09. Какие три ещё не просмотренные активные кошки рекомендовать пользователю 11? Исключить собственные карточки; сортировать по лайкам.

Индексы: uq_swipe_account_pet, ix_swipe_pet, ix_pet_account, pk_account.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                                    QUERY PLAN                                                                    
--------------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=6.54..6.55 rows=1 width=22) (actual time=0.085..0.086 rows=3 loops=1)
   Buffers: shared hit=7
   ->  Sort  (cost=6.54..6.55 rows=1 width=22) (actual time=0.084..0.085 rows=3 loops=1)
         Sort Key: (COALESCE((count(*) FILTER (WHERE (swipe.direction = 'like'::text))), '0'::bigint)) DESC, p.pet_id
         Sort Method: quicksort  Memory: 25kB
         Buffers: shared hit=7
         ->  Hash Join  (cost=5.28..6.53 rows=1 width=22) (actual time=0.067..0.070 rows=4 loops=1)
               Hash Cond: (owner.account_id = p.account_id)
               Buffers: shared hit=4
               ->  Seq Scan on account owner  (cost=0.00..1.18 rows=17 width=8) (actual time=0.003..0.004 rows=17 loops=1)
                     Filter: is_active
                     Rows Removed by Filter: 1
                     Buffers: shared hit=1
               ->  Hash  (cost=5.27..5.27 rows=1 width=30) (actual time=0.055..0.056 rows=4 loops=1)
                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                     Buffers: shared hit=3
                     ->  Hash Right Join  (cost=4.97..5.27 rows=1 width=30) (actual time=0.051..0.055 rows=4 loops=1)
                           Hash Cond: (swipe.pet_id = p.pet_id)
                           Buffers: shared hit=3
                           ->  HashAggregate  (cost=1.84..1.96 rows=12 width=16) (actual time=0.011..0.013 rows=12 loops=1)
                                 Group Key: swipe.pet_id
                                 Batches: 1  Memory Usage: 24kB
                                 Buffers: shared hit=1
                                 ->  Seq Scan on swipe  (cost=0.00..1.48 rows=48 width=13) (actual time=0.001..0.003 rows=48 loops=1)
                                       Buffers: shared hit=1
                           ->  Hash  (cost=3.12..3.12 rows=1 width=22) (actual time=0.028..0.029 rows=4 loops=1)
                                 Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                 Buffers: shared hit=2
                                 ->  Hash Right Join  (cost=1.50..3.12 rows=1 width=22) (actual time=0.026..0.027 rows=4 loops=1)
                                       Hash Cond: (seen.pet_id = p.pet_id)
                                       Filter: (seen.swipe_id IS NULL)
                                       Rows Removed by Filter: 8
                                       Buffers: shared hit=2
                                       ->  Seq Scan on swipe seen  (cost=0.00..1.60 rows=8 width=16) (actual time=0.004..0.005 rows=8 loops=1)
                                             Filter: (account_id = 11)
                                             Rows Removed by Filter: 40
                                             Buffers: shared hit=1
                                       ->  Hash  (cost=1.36..1.36 rows=11 width=22) (actual time=0.008..0.009 rows=12 loops=1)
                                             Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                             Buffers: shared hit=1
                                             ->  Seq Scan on pet p  (cost=0.00..1.36 rows=11 width=22) (actual time=0.002..0.004 rows=12 loops=1)
                                                   Filter: (is_active AND (account_id <> 11) AND (species = 'cat'::text))
                                                   Rows Removed by Filter: 12
                                                   Buffers: shared hit=1
 Planning:
   Buffers: shared hit=206
 Planning Time: 0.620 ms
 Execution Time: 0.161 ms
(48 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                                    
--------------------------------------------------------------------------------------------------------------------------------------------------
 Limit  (cost=6.54..6.55 rows=1 width=22) (actual time=0.086..0.087 rows=3 loops=1)
   Buffers: shared hit=7
   ->  Sort  (cost=6.54..6.55 rows=1 width=22) (actual time=0.085..0.086 rows=3 loops=1)
         Sort Key: (COALESCE((count(*) FILTER (WHERE (swipe.direction = 'like'::text))), '0'::bigint)) DESC, p.pet_id
         Sort Method: quicksort  Memory: 25kB
         Buffers: shared hit=7
         ->  Hash Join  (cost=5.28..6.53 rows=1 width=22) (actual time=0.067..0.070 rows=4 loops=1)
               Hash Cond: (owner.account_id = p.account_id)
               Buffers: shared hit=4
               ->  Seq Scan on account owner  (cost=0.00..1.18 rows=17 width=8) (actual time=0.003..0.005 rows=17 loops=1)
                     Filter: is_active
                     Rows Removed by Filter: 1
                     Buffers: shared hit=1
               ->  Hash  (cost=5.27..5.27 rows=1 width=30) (actual time=0.056..0.056 rows=4 loops=1)
                     Buckets: 1024  Batches: 1  Memory Usage: 9kB
                     Buffers: shared hit=3
                     ->  Hash Right Join  (cost=4.97..5.27 rows=1 width=30) (actual time=0.051..0.054 rows=4 loops=1)
                           Hash Cond: (swipe.pet_id = p.pet_id)
                           Buffers: shared hit=3
                           ->  HashAggregate  (cost=1.84..1.96 rows=12 width=16) (actual time=0.012..0.013 rows=12 loops=1)
                                 Group Key: swipe.pet_id
                                 Batches: 1  Memory Usage: 24kB
                                 Buffers: shared hit=1
                                 ->  Seq Scan on swipe  (cost=0.00..1.48 rows=48 width=13) (actual time=0.001..0.002 rows=48 loops=1)
                                       Buffers: shared hit=1
                           ->  Hash  (cost=3.12..3.12 rows=1 width=22) (actual time=0.029..0.029 rows=4 loops=1)
                                 Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                 Buffers: shared hit=2
                                 ->  Hash Right Join  (cost=1.50..3.12 rows=1 width=22) (actual time=0.026..0.027 rows=4 loops=1)
                                       Hash Cond: (seen.pet_id = p.pet_id)
                                       Filter: (seen.swipe_id IS NULL)
                                       Rows Removed by Filter: 8
                                       Buffers: shared hit=2
                                       ->  Seq Scan on swipe seen  (cost=0.00..1.60 rows=8 width=16) (actual time=0.002..0.003 rows=8 loops=1)
                                             Filter: (account_id = 11)
                                             Rows Removed by Filter: 40
                                             Buffers: shared hit=1
                                       ->  Hash  (cost=1.36..1.36 rows=11 width=22) (actual time=0.010..0.010 rows=12 loops=1)
                                             Buckets: 1024  Batches: 1  Memory Usage: 9kB
                                             Buffers: shared hit=1
                                             ->  Seq Scan on pet p  (cost=0.00..1.36 rows=11 width=22) (actual time=0.003..0.005 rows=12 loops=1)
                                                   Filter: (is_active AND (account_id <> 11) AND (species = 'cat'::text))
                                                   Rows Removed by Filter: 12
                                                   Buffers: shared hit=1
 Planning:
   Buffers: shared hit=272
 Planning Time: 0.732 ms
 Execution Time: 0.165 ms
(48 rows)
```

**Вывод.** До: Seq Scan; 0.161 мс. После: Seq Scan; 0.165 мс. На малом объёме ускорение не доказано.

## Запрос 10. Какая ближайшая запланированная встреча есть у каждого активного питомца на момент 7 апреля 2026, 00:00 UTC? Питомцев без встреч сохранить.

Индексы: ix_meeting_pet, pk_pet; GiST-индексы EXCLUDE.

### До явных индексов

```text
BEGIN
DROP INDEX
                                                                             QUERY PLAN                                                                             
--------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=29.62..29.67 rows=22 width=48) (actual time=0.269..0.271 rows=22 loops=1)
   Sort Key: p.pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=32
   ->  Nested Loop Left Join  (cost=1.25..29.12 rows=22 width=48) (actual time=0.083..0.219 rows=22 loops=1)
         Buffers: shared hit=29
         ->  Seq Scan on pet p  (cost=0.00..1.24 rows=22 width=14) (actual time=0.010..0.017 rows=22 loops=1)
               Filter: is_active
               Rows Removed by Filter: 2
               Buffers: shared hit=1
         ->  Limit  (cost=1.25..1.26 rows=1 width=34) (actual time=0.009..0.009 rows=0 loops=22)
               Buffers: shared hit=28
               ->  Sort  (cost=1.25..1.26 rows=1 width=34) (actual time=0.008..0.008 rows=0 loops=22)
                     Sort Key: (lower(m.period)), m.meeting_id
                     Sort Method: quicksort  Memory: 25kB
                     Buffers: shared hit=28
                     ->  Seq Scan on meeting m  (cost=0.00..1.24 rows=1 width=34) (actual time=0.004..0.004 rows=0 loops=22)
                           Filter: ((pet_id = p.pet_id) AND (status = 'scheduled'::text) AND (lower(period) >= '2026-04-07 00:00:00+00'::timestamp with time zone))
                           Rows Removed by Filter: 12
                           Buffers: shared hit=25
 Planning:
   Buffers: shared hit=218
 Planning Time: 0.793 ms
 Execution Time: 0.356 ms
(24 rows)

ROLLBACK
```

### После создания индексов

```text
QUERY PLAN                                                                             
--------------------------------------------------------------------------------------------------------------------------------------------------------------------
 Sort  (cost=29.62..29.67 rows=22 width=48) (actual time=0.096..0.097 rows=22 loops=1)
   Sort Key: p.pet_id
   Sort Method: quicksort  Memory: 25kB
   Buffers: shared hit=32
   ->  Nested Loop Left Join  (cost=1.25..29.12 rows=22 width=48) (actual time=0.041..0.074 rows=22 loops=1)
         Buffers: shared hit=29
         ->  Seq Scan on pet p  (cost=0.00..1.24 rows=22 width=14) (actual time=0.006..0.008 rows=22 loops=1)
               Filter: is_active
               Rows Removed by Filter: 2
               Buffers: shared hit=1
         ->  Limit  (cost=1.25..1.26 rows=1 width=34) (actual time=0.003..0.003 rows=0 loops=22)
               Buffers: shared hit=28
               ->  Sort  (cost=1.25..1.26 rows=1 width=34) (actual time=0.003..0.003 rows=0 loops=22)
                     Sort Key: (lower(m.period)), m.meeting_id
                     Sort Method: quicksort  Memory: 25kB
                     Buffers: shared hit=28
                     ->  Seq Scan on meeting m  (cost=0.00..1.24 rows=1 width=34) (actual time=0.001..0.001 rows=0 loops=22)
                           Filter: ((pet_id = p.pet_id) AND (status = 'scheduled'::text) AND (lower(period) >= '2026-04-07 00:00:00+00'::timestamp with time zone))
                           Rows Removed by Filter: 12
                           Buffers: shared hit=25
 Planning:
   Buffers: shared hit=276
 Planning Time: 0.740 ms
 Execution Time: 0.140 ms
(24 rows)
```

**Вывод.** До: Seq Scan; 0.356 мс. После: Seq Scan; 0.140 мс. На малом объёме ускорение не доказано.
