--
-- PostgreSQL database dump
--

\restrict PVpAWjaSSMnPl7nWUuPmxPtQbwejmLqlvdnfdjSCoRBh2FuL2afXVjJUOx4Vg1E

-- Dumped from database version 14.23 (Ubuntu 14.23-0ubuntu0.22.04.1)
-- Dumped by pg_dump version 14.23 (Ubuntu 14.23-0ubuntu0.22.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: books; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.books (id, title, author, isbn, year, status) FROM stdin;
2	Преступление и наказание	Фёдор Достоевский	978-5-17-090630-4	1866	available
3	Мастер и Маргарита	Михаил Булгаков	978-5-17-118366-7	1967	issued
4	Евгений Онегин	Александр Пушкин	978-5-389-07425-3	1833	available
6	Азбука	Лев Толстой	978-5-00-000001-1	1872	available
7	Дубровский	Александр Пушкин	978-5-00-000002-8	1841	available
1	Война и мир	Лев Толстой	978-5-699-12014-7	1869	reserved
\.


--
-- Data for Name: clients; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.clients (id, name, email, reg_date) FROM stdin;
2	Петрова Анна Сергеевна	petrova@library.local	2026-05-26
3	Сидоров Олег Михайлович	sidorov@library.local	2026-05-26
4	Кузнецова Мария Павловна	kuznetsova@library.local	2026-05-26
6	Тест client01	client01_test@library.local	2026-05-26
7	Тест client02	client02_test@library.local	2026-05-26
1	Иванов Иван Иванович	updated_client04@library.local	2026-05-26
\.


--
-- Name: books_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.books_id_seq', 7, true);


--
-- Name: clients_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.clients_id_seq', 7, true);


--
-- PostgreSQL database dump complete
--

\unrestrict PVpAWjaSSMnPl7nWUuPmxPtQbwejmLqlvdnfdjSCoRBh2FuL2afXVjJUOx4Vg1E

