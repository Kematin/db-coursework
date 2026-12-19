--
-- PostgreSQL database dump
--

\restrict BD7rBKEeS9Z1Q6h86uCxA7EXlnAYZVu4pisTfEYM4CHUZMmdkPXLgDc7qBOORwc

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg13+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS "r.agishev";
--
-- Name: r.agishev; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE "r.agishev" WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'en_US.utf8';


\unrestrict BD7rBKEeS9Z1Q6h86uCxA7EXlnAYZVu4pisTfEYM4CHUZMmdkPXLgDc7qBOORwc
\connect "r.agishev"
\restrict BD7rBKEeS9Z1Q6h86uCxA7EXlnAYZVu4pisTfEYM4CHUZMmdkPXLgDc7qBOORwc

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: account; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.account (
    account_id bigint NOT NULL,
    email text NOT NULL,
    first_name text NOT NULL,
    last_name text,
    bio text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_account_bio CHECK (((bio IS NULL) OR (length(bio) <= 1000))),
    CONSTRAINT ck_account_email CHECK (((length(email) <= 320) AND (email = lower(email)) AND (email ~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$'::text))),
    CONSTRAINT ck_account_first_name CHECK (((length(btrim(first_name)) >= 1) AND (length(btrim(first_name)) <= 100))),
    CONSTRAINT ck_account_last_name CHECK (((last_name IS NULL) OR ((length(btrim(last_name)) >= 1) AND (length(btrim(last_name)) <= 100))))
);


--
-- Name: account_account_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.account ALTER COLUMN account_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.account_account_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: meeting; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.meeting (
    meeting_id bigint NOT NULL,
    account_id bigint NOT NULL,
    pet_id bigint NOT NULL,
    period tstzrange NOT NULL,
    status text DEFAULT 'scheduled'::text NOT NULL,
    location text NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_meeting_location CHECK (((length(btrim(location)) >= 1) AND (length(btrim(location)) <= 200))),
    CONSTRAINT ck_meeting_notes CHECK (((notes IS NULL) OR (length(notes) <= 1000))),
    CONSTRAINT ck_meeting_period CHECK (((NOT isempty(period)) AND (NOT lower_inf(period)) AND (NOT upper_inf(period)) AND lower_inc(period) AND (NOT upper_inc(period)) AND (((upper(period) - lower(period)) >= '00:15:00'::interval) AND ((upper(period) - lower(period)) <= '02:00:00'::interval)))),
    CONSTRAINT ck_meeting_status CHECK ((status = ANY (ARRAY['scheduled'::text, 'completed'::text, 'cancelled'::text])))
);


--
-- Name: meeting_meeting_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.meeting ALTER COLUMN meeting_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.meeting_meeting_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pet; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pet (
    pet_id bigint NOT NULL,
    account_id bigint NOT NULL,
    name text NOT NULL,
    species text NOT NULL,
    age_months smallint,
    bio text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_pet_age CHECK (((age_months >= 0) AND (age_months <= 360))),
    CONSTRAINT ck_pet_bio CHECK (((bio IS NULL) OR (length(bio) <= 1000))),
    CONSTRAINT ck_pet_name CHECK (((length(btrim(name)) >= 1) AND (length(btrim(name)) <= 100))),
    CONSTRAINT ck_pet_species CHECK ((species = ANY (ARRAY['cat'::text, 'dog'::text, 'rabbit'::text])))
);


--
-- Name: pet_pet_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pet ALTER COLUMN pet_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pet_pet_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pet_photo; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pet_photo (
    pet_photo_id bigint NOT NULL,
    pet_id bigint NOT NULL,
    url text NOT NULL,
    sort_order smallint NOT NULL,
    caption text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_pet_photo_caption CHECK (((caption IS NULL) OR (length(caption) <= 200))),
    CONSTRAINT ck_pet_photo_sort_order CHECK ((sort_order > 0)),
    CONSTRAINT ck_pet_photo_url CHECK (((length(url) <= 2048) AND (url ~ '^https://[^[:space:]]+$'::text)))
);


--
-- Name: pet_photo_pet_photo_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.pet_photo ALTER COLUMN pet_photo_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pet_photo_pet_photo_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: swipe; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.swipe (
    swipe_id bigint NOT NULL,
    account_id bigint NOT NULL,
    pet_id bigint NOT NULL,
    direction text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_swipe_direction CHECK ((direction = ANY (ARRAY['like'::text, 'dislike'::text])))
);


--
-- Name: swipe_swipe_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.swipe ALTER COLUMN swipe_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.swipe_swipe_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: account; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.account (account_id, email, first_name, last_name, bio, is_active, created_at) FROM stdin;
1	person1@example.org	Person 1	Family 1	Looking for a companion	t	2026-01-02 09:00:00+00
2	person2@example.org	Person 2	Family 2	Looking for a companion	t	2026-01-03 09:00:00+00
3	person3@example.org	Person 3	Family 3	\N	t	2026-01-04 09:00:00+00
4	person4@example.org	Person 4	\N	Looking for a companion	t	2026-01-05 09:00:00+00
5	person5@example.org	Person 5	Family 5	Looking for a companion	t	2026-01-06 09:00:00+00
6	person6@example.org	Person 6	Family 6	\N	t	2026-01-07 09:00:00+00
7	person7@example.org	Person 7	Family 7	Looking for a companion	t	2026-01-08 09:00:00+00
8	person8@example.org	Person 8	\N	Looking for a companion	t	2026-01-09 09:00:00+00
9	person9@example.org	Person 9	Family 9	\N	t	2026-01-10 09:00:00+00
10	person10@example.org	Person 10	Family 10	Looking for a companion	t	2026-01-11 09:00:00+00
11	person11@example.org	Person 11	Family 11	Looking for a companion	t	2026-01-12 09:00:00+00
12	person12@example.org	Person 12	\N	\N	t	2026-01-13 09:00:00+00
13	person13@example.org	Person 13	Family 13	Looking for a companion	t	2026-01-14 09:00:00+00
14	person14@example.org	Person 14	Family 14	Looking for a companion	t	2026-01-15 09:00:00+00
15	person15@example.org	Person 15	Family 15	\N	t	2026-01-16 09:00:00+00
16	person16@example.org	Person 16	\N	Looking for a companion	t	2026-01-17 09:00:00+00
17	person17@example.org	Person 17	Family 17	Looking for a companion	t	2026-01-18 09:00:00+00
18	person18@example.org	Person 18	Family 18	\N	f	2026-01-19 09:00:00+00
\.


--
-- Data for Name: meeting; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.meeting (meeting_id, account_id, pet_id, period, status, location, notes, created_at) FROM stdin;
1	11	1	["2026-04-01 10:00:00+00","2026-04-01 10:15:00+00")	completed	Adoption center 2	\N	2026-03-20 09:00:00+00
2	12	2	["2026-04-02 10:00:00+00","2026-04-02 12:00:00+00")	completed	Adoption center 3	\N	2026-03-20 09:00:00+00
3	13	3	["2026-04-03 10:00:00+00","2026-04-03 11:00:00+00")	completed	Adoption center 1	\N	2026-03-20 09:00:00+00
4	14	4	["2026-04-04 10:00:00+00","2026-04-04 11:00:00+00")	completed	Adoption center 2	\N	2026-03-20 09:00:00+00
5	15	5	["2026-04-05 10:00:00+00","2026-04-05 11:00:00+00")	completed	Adoption center 3	\N	2026-03-20 09:00:00+00
6	16	6	["2026-04-06 10:00:00+00","2026-04-06 11:00:00+00")	completed	Adoption center 1	\N	2026-03-20 09:00:00+00
7	11	7	["2026-04-07 10:00:00+00","2026-04-07 11:00:00+00")	scheduled	Adoption center 2	\N	2026-03-20 09:00:00+00
8	12	8	["2026-04-08 10:00:00+00","2026-04-08 11:00:00+00")	cancelled	Adoption center 3	\N	2026-03-20 09:00:00+00
9	13	9	["2026-04-09 10:00:00+00","2026-04-09 11:00:00+00")	scheduled	Adoption center 1	\N	2026-03-20 09:00:00+00
10	14	10	["2026-04-10 10:00:00+00","2026-04-10 11:00:00+00")	scheduled	Adoption center 2	\N	2026-03-20 09:00:00+00
11	15	1	["2026-04-11 10:00:00+00","2026-04-11 11:00:00+00")	scheduled	Adoption center 3	\N	2026-03-20 09:00:00+00
12	16	2	["2026-04-12 10:00:00+00","2026-04-12 11:00:00+00")	cancelled	Adoption center 1	\N	2026-03-20 09:00:00+00
\.


--
-- Data for Name: pet; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pet (pet_id, account_id, name, species, age_months, bio, is_active, created_at) FROM stdin;
1	1	Pet 1	cat	0	Needs a caring home	t	2026-02-02 10:00:00+00
2	2	Pet 2	cat	360	Needs a caring home	t	2026-02-03 10:00:00+00
3	3	Pet 3	cat	9	Needs a caring home	t	2026-02-04 10:00:00+00
4	4	Pet 4	cat	12	\N	t	2026-02-05 10:00:00+00
5	5	Pet 5	cat	15	Needs a caring home	t	2026-02-06 10:00:00+00
6	6	Pet 6	cat	18	Needs a caring home	t	2026-02-07 10:00:00+00
7	7	Pet 7	cat	\N	Needs a caring home	t	2026-02-08 10:00:00+00
8	8	Pet 8	cat	24	\N	t	2026-02-09 10:00:00+00
9	9	Pet 9	cat	27	Needs a caring home	t	2026-02-10 10:00:00+00
10	10	Pet 10	cat	30	Needs a caring home	t	2026-02-11 10:00:00+00
11	1	Pet 11	cat	33	Needs a caring home	t	2026-02-12 10:00:00+00
12	2	Pet 12	cat	36	\N	t	2026-02-13 10:00:00+00
13	3	Pet 13	dog	39	Needs a caring home	t	2026-02-14 10:00:00+00
14	4	Pet 14	dog	\N	Needs a caring home	t	2026-02-15 10:00:00+00
15	5	Pet 15	dog	45	Needs a caring home	t	2026-02-16 10:00:00+00
16	6	Pet 16	dog	48	\N	t	2026-02-17 10:00:00+00
17	7	Pet 17	dog	51	Needs a caring home	t	2026-02-18 10:00:00+00
18	8	Pet 18	dog	54	Needs a caring home	t	2026-02-19 10:00:00+00
19	9	Pet 19	rabbit	57	Needs a caring home	t	2026-02-20 10:00:00+00
20	10	Pet 20	rabbit	60	\N	f	2026-02-21 10:00:00+00
21	1	Pet 21	rabbit	\N	Needs a caring home	t	2026-02-22 10:00:00+00
22	2	Pet 22	rabbit	66	Needs a caring home	t	2026-02-23 10:00:00+00
23	3	Pet 23	rabbit	69	Needs a caring home	t	2026-02-24 10:00:00+00
24	4	Pet 24	rabbit	72	\N	f	2026-02-25 10:00:00+00
\.


--
-- Data for Name: pet_photo; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pet_photo (pet_photo_id, pet_id, url, sort_order, caption, created_at) FROM stdin;
1	1	https://example.org/pets/1/1.jpg	1	Portrait of Pet 1	2026-03-01 09:00:00+00
2	2	https://example.org/pets/2/1.jpg	1	Portrait of Pet 2	2026-03-01 09:00:00+00
3	3	https://example.org/pets/3/1.jpg	1	Portrait of Pet 3	2026-03-01 09:00:00+00
4	4	https://example.org/pets/4/1.jpg	1	\N	2026-03-01 09:00:00+00
5	5	https://example.org/pets/5/1.jpg	1	Portrait of Pet 5	2026-03-01 09:00:00+00
6	6	https://example.org/pets/6/1.jpg	1	Portrait of Pet 6	2026-03-01 09:00:00+00
7	7	https://example.org/pets/7/1.jpg	1	Portrait of Pet 7	2026-03-01 09:00:00+00
8	8	https://example.org/pets/8/1.jpg	1	\N	2026-03-01 09:00:00+00
9	9	https://example.org/pets/9/1.jpg	1	Portrait of Pet 9	2026-03-01 09:00:00+00
10	10	https://example.org/pets/10/1.jpg	1	Portrait of Pet 10	2026-03-01 09:00:00+00
11	11	https://example.org/pets/11/1.jpg	1	Portrait of Pet 11	2026-03-01 09:00:00+00
12	12	https://example.org/pets/12/1.jpg	1	\N	2026-03-01 09:00:00+00
13	13	https://example.org/pets/13/1.jpg	1	Portrait of Pet 13	2026-03-01 09:00:00+00
14	14	https://example.org/pets/14/1.jpg	1	Portrait of Pet 14	2026-03-01 09:00:00+00
15	15	https://example.org/pets/15/1.jpg	1	Portrait of Pet 15	2026-03-01 09:00:00+00
16	16	https://example.org/pets/16/1.jpg	1	\N	2026-03-01 09:00:00+00
17	17	https://example.org/pets/17/1.jpg	1	Portrait of Pet 17	2026-03-01 09:00:00+00
18	18	https://example.org/pets/18/1.jpg	1	Portrait of Pet 18	2026-03-01 09:00:00+00
19	19	https://example.org/pets/19/1.jpg	1	Portrait of Pet 19	2026-03-01 09:00:00+00
20	20	https://example.org/pets/20/1.jpg	1	\N	2026-03-01 09:00:00+00
21	1	https://example.org/pets/1/2.jpg	2	Playing	2026-03-02 09:00:00+00
22	2	https://example.org/pets/2/2.jpg	2	Playing	2026-03-02 09:00:00+00
23	3	https://example.org/pets/3/2.jpg	2	Playing	2026-03-02 09:00:00+00
24	4	https://example.org/pets/4/2.jpg	2	Playing	2026-03-02 09:00:00+00
25	5	https://example.org/pets/5/2.jpg	2	Playing	2026-03-02 09:00:00+00
26	6	https://example.org/pets/6/2.jpg	2	Playing	2026-03-02 09:00:00+00
\.


--
-- Data for Name: swipe; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.swipe (swipe_id, account_id, pet_id, direction, created_at) FROM stdin;
1	11	2	like	2026-03-02 01:00:00+00
2	11	3	like	2026-03-02 02:00:00+00
3	11	5	dislike	2026-03-02 04:00:00+00
4	11	6	like	2026-03-02 05:00:00+00
5	11	8	like	2026-03-02 07:00:00+00
6	11	9	dislike	2026-03-02 08:00:00+00
7	11	11	like	2026-03-02 10:00:00+00
8	11	12	like	2026-03-02 11:00:00+00
9	12	1	like	2026-03-02 01:00:00+00
10	12	2	like	2026-03-02 02:00:00+00
11	12	4	dislike	2026-03-02 04:00:00+00
12	12	5	like	2026-03-02 05:00:00+00
13	12	7	like	2026-03-02 07:00:00+00
14	12	8	dislike	2026-03-02 08:00:00+00
15	12	10	like	2026-03-02 10:00:00+00
16	12	11	like	2026-03-02 11:00:00+00
17	13	1	like	2026-03-02 02:00:00+00
18	13	3	dislike	2026-03-02 04:00:00+00
19	13	4	like	2026-03-02 05:00:00+00
20	13	6	like	2026-03-02 07:00:00+00
21	13	7	dislike	2026-03-02 08:00:00+00
22	13	9	like	2026-03-02 10:00:00+00
23	13	10	like	2026-03-02 11:00:00+00
24	13	12	like	2026-03-02 13:00:00+00
25	14	2	dislike	2026-03-02 04:00:00+00
26	14	3	like	2026-03-02 05:00:00+00
27	14	5	like	2026-03-02 07:00:00+00
28	14	6	dislike	2026-03-02 08:00:00+00
29	14	8	like	2026-03-02 10:00:00+00
30	14	9	like	2026-03-02 11:00:00+00
31	14	11	like	2026-03-02 13:00:00+00
32	14	12	like	2026-03-02 14:00:00+00
33	15	1	dislike	2026-03-02 04:00:00+00
34	15	2	like	2026-03-02 05:00:00+00
35	15	4	like	2026-03-02 07:00:00+00
36	15	5	dislike	2026-03-02 08:00:00+00
37	15	7	like	2026-03-02 10:00:00+00
38	15	8	like	2026-03-02 11:00:00+00
39	15	10	like	2026-03-02 13:00:00+00
40	15	11	like	2026-03-02 14:00:00+00
41	16	1	like	2026-03-02 05:00:00+00
42	16	3	like	2026-03-02 07:00:00+00
43	16	4	dislike	2026-03-02 08:00:00+00
44	16	6	like	2026-03-02 10:00:00+00
45	16	7	like	2026-03-02 11:00:00+00
46	16	9	like	2026-03-02 13:00:00+00
47	16	10	like	2026-03-02 14:00:00+00
48	16	12	dislike	2026-03-02 16:00:00+00
\.


--
-- Name: account_account_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.account_account_id_seq', 18, true);


--
-- Name: meeting_meeting_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.meeting_meeting_id_seq', 12, true);


--
-- Name: pet_pet_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pet_pet_id_seq', 24, true);


--
-- Name: pet_photo_pet_photo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pet_photo_pet_photo_id_seq', 26, true);


--
-- Name: swipe_swipe_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.swipe_swipe_id_seq', 48, true);


--
-- Name: meeting ex_meeting_account_period; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT ex_meeting_account_period EXCLUDE USING gist (account_id WITH =, period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: meeting ex_meeting_pet_period; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT ex_meeting_pet_period EXCLUDE USING gist (pet_id WITH =, period WITH &&) WHERE ((status <> 'cancelled'::text));


--
-- Name: account pk_account; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account
    ADD CONSTRAINT pk_account PRIMARY KEY (account_id);


--
-- Name: meeting pk_meeting; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT pk_meeting PRIMARY KEY (meeting_id);


--
-- Name: pet pk_pet; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pet
    ADD CONSTRAINT pk_pet PRIMARY KEY (pet_id);


--
-- Name: pet_photo pk_pet_photo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pet_photo
    ADD CONSTRAINT pk_pet_photo PRIMARY KEY (pet_photo_id);


--
-- Name: swipe pk_swipe; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe
    ADD CONSTRAINT pk_swipe PRIMARY KEY (swipe_id);


--
-- Name: account uq_account_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.account
    ADD CONSTRAINT uq_account_email UNIQUE (email);


--
-- Name: meeting uq_meeting_account_pet_period; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT uq_meeting_account_pet_period UNIQUE (account_id, pet_id, period);


--
-- Name: pet_photo uq_pet_photo_order; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pet_photo
    ADD CONSTRAINT uq_pet_photo_order UNIQUE (pet_id, sort_order);


--
-- Name: pet_photo uq_pet_photo_url; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pet_photo
    ADD CONSTRAINT uq_pet_photo_url UNIQUE (pet_id, url);


--
-- Name: swipe uq_swipe_account_pet; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe
    ADD CONSTRAINT uq_swipe_account_pet UNIQUE (account_id, pet_id);


--
-- Name: ix_meeting_pet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_meeting_pet ON public.meeting USING btree (pet_id);


--
-- Name: ix_pet_account; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pet_account ON public.pet USING btree (account_id);


--
-- Name: ix_pet_active_species_age; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_pet_active_species_age ON public.pet USING btree (species, age_months, pet_id) WHERE is_active;


--
-- Name: ix_swipe_pet; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_swipe_pet ON public.swipe USING btree (pet_id);


--
-- Name: meeting fk_meeting_account; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT fk_meeting_account FOREIGN KEY (account_id) REFERENCES public.account(account_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: meeting fk_meeting_pet; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.meeting
    ADD CONSTRAINT fk_meeting_pet FOREIGN KEY (pet_id) REFERENCES public.pet(pet_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pet fk_pet_account; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pet
    ADD CONSTRAINT fk_pet_account FOREIGN KEY (account_id) REFERENCES public.account(account_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pet_photo fk_pet_photo_pet; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pet_photo
    ADD CONSTRAINT fk_pet_photo_pet FOREIGN KEY (pet_id) REFERENCES public.pet(pet_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: swipe fk_swipe_account; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe
    ADD CONSTRAINT fk_swipe_account FOREIGN KEY (account_id) REFERENCES public.account(account_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: swipe fk_swipe_pet; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.swipe
    ADD CONSTRAINT fk_swipe_pet FOREIGN KEY (pet_id) REFERENCES public.pet(pet_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict BD7rBKEeS9Z1Q6h86uCxA7EXlnAYZVu4pisTfEYM4CHUZMmdkPXLgDc7qBOORwc

