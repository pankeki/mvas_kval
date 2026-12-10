--
-- PostgreSQL database dump
--

\restrict djnbuq6pmCF9VJUJxuJeWe0q1UqZkEPdC32W1NaMMByLme71Ru8jR6jssqqXfd0

-- Dumped from database version 16.15 (Debian 16.15-1.pgdg13+2)
-- Dumped by pg_dump version 16.15 (Debian 16.15-1.pgdg13+2)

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: active_storage_attachments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.active_storage_attachments (
    id bigint NOT NULL,
    name character varying NOT NULL,
    record_type character varying NOT NULL,
    record_id bigint NOT NULL,
    blob_id bigint NOT NULL,
    created_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.active_storage_attachments OWNER TO postgres;

--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.active_storage_attachments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.active_storage_attachments_id_seq OWNER TO postgres;

--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.active_storage_attachments_id_seq OWNED BY public.active_storage_attachments.id;


--
-- Name: active_storage_blobs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.active_storage_blobs (
    id bigint NOT NULL,
    key character varying NOT NULL,
    filename character varying NOT NULL,
    content_type character varying,
    metadata text,
    service_name character varying NOT NULL,
    byte_size bigint NOT NULL,
    checksum character varying,
    created_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.active_storage_blobs OWNER TO postgres;

--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.active_storage_blobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.active_storage_blobs_id_seq OWNER TO postgres;

--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.active_storage_blobs_id_seq OWNED BY public.active_storage_blobs.id;


--
-- Name: active_storage_variant_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.active_storage_variant_records (
    id bigint NOT NULL,
    blob_id bigint NOT NULL,
    variation_digest character varying NOT NULL
);


ALTER TABLE public.active_storage_variant_records OWNER TO postgres;

--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.active_storage_variant_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.active_storage_variant_records_id_seq OWNER TO postgres;

--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.active_storage_variant_records_id_seq OWNED BY public.active_storage_variant_records.id;


--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.ar_internal_metadata OWNER TO postgres;

--
-- Name: medication_courses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medication_courses (
    id bigint NOT NULL,
    pet_id bigint NOT NULL,
    medication_id bigint NOT NULL,
    dose character varying(100) NOT NULL,
    frequency character varying(150) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    notes character varying(150),
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    vet_visit_id bigint
);


ALTER TABLE public.medication_courses OWNER TO postgres;

--
-- Name: medication_courses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.medication_courses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.medication_courses_id_seq OWNER TO postgres;

--
-- Name: medication_courses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.medication_courses_id_seq OWNED BY public.medication_courses.id;


--
-- Name: medications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medications (
    id bigint NOT NULL,
    name character varying(150) NOT NULL,
    description text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.medications OWNER TO postgres;

--
-- Name: medications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.medications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.medications_id_seq OWNER TO postgres;

--
-- Name: medications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.medications_id_seq OWNED BY public.medications.id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    message text NOT NULL,
    read boolean DEFAULT false NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    pet_id bigint,
    vaccination_id bigint,
    vet_visit_id bigint,
    medication_course_id bigint
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notifications_id_seq OWNER TO postgres;

--
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- Name: pets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pets (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    species character varying(100) NOT NULL,
    breed character varying(100),
    gender character varying(15) NOT NULL,
    birth_date date,
    microchip_number text,
    photo character varying(250),
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.pets OWNER TO postgres;

--
-- Name: pets_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pets_id_seq OWNER TO postgres;

--
-- Name: pets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pets_id_seq OWNED BY public.pets.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


ALTER TABLE public.schema_migrations OWNER TO postgres;

--
-- Name: system_configurations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_configurations (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    value text,
    description text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.system_configurations OWNER TO postgres;

--
-- Name: system_configurations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_configurations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_configurations_id_seq OWNER TO postgres;

--
-- Name: system_configurations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.system_configurations_id_seq OWNED BY public.system_configurations.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    email character varying(254) DEFAULT ''::character varying NOT NULL,
    encrypted_password character varying(250) DEFAULT ''::character varying NOT NULL,
    remember_created_at timestamp(6) without time zone,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    role character varying(25) DEFAULT 'owner'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: vaccinations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaccinations (
    id bigint NOT NULL,
    pet_id bigint NOT NULL,
    vaccine_id bigint NOT NULL,
    vaccination_date date NOT NULL,
    next_vaccination_date date,
    notes text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    clinic character varying(150),
    vet_visit_id bigint NOT NULL
);


ALTER TABLE public.vaccinations OWNER TO postgres;

--
-- Name: vaccinations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vaccinations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.vaccinations_id_seq OWNER TO postgres;

--
-- Name: vaccinations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vaccinations_id_seq OWNED BY public.vaccinations.id;


--
-- Name: vaccines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaccines (
    id bigint NOT NULL,
    name character varying(150) NOT NULL,
    description character varying(1000),
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.vaccines OWNER TO postgres;

--
-- Name: vaccines_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vaccines_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.vaccines_id_seq OWNER TO postgres;

--
-- Name: vaccines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vaccines_id_seq OWNED BY public.vaccines.id;


--
-- Name: vet_visits; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vet_visits (
    id bigint NOT NULL,
    pet_id bigint NOT NULL,
    visit_date date NOT NULL,
    veterinarian character varying(150) NOT NULL,
    clinic character varying(150) NOT NULL,
    diagnosis character varying(150),
    treatment character varying(150),
    notes text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


ALTER TABLE public.vet_visits OWNER TO postgres;

--
-- Name: vet_visits_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vet_visits_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.vet_visits_id_seq OWNER TO postgres;

--
-- Name: vet_visits_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vet_visits_id_seq OWNED BY public.vet_visits.id;


--
-- Name: active_storage_attachments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_attachments ALTER COLUMN id SET DEFAULT nextval('public.active_storage_attachments_id_seq'::regclass);


--
-- Name: active_storage_blobs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_blobs ALTER COLUMN id SET DEFAULT nextval('public.active_storage_blobs_id_seq'::regclass);


--
-- Name: active_storage_variant_records id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_variant_records ALTER COLUMN id SET DEFAULT nextval('public.active_storage_variant_records_id_seq'::regclass);


--
-- Name: medication_courses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_courses ALTER COLUMN id SET DEFAULT nextval('public.medication_courses_id_seq'::regclass);


--
-- Name: medications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medications ALTER COLUMN id SET DEFAULT nextval('public.medications_id_seq'::regclass);


--
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- Name: pets id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets ALTER COLUMN id SET DEFAULT nextval('public.pets_id_seq'::regclass);


--
-- Name: system_configurations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_configurations ALTER COLUMN id SET DEFAULT nextval('public.system_configurations_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: vaccinations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations ALTER COLUMN id SET DEFAULT nextval('public.vaccinations_id_seq'::regclass);


--
-- Name: vaccines id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccines ALTER COLUMN id SET DEFAULT nextval('public.vaccines_id_seq'::regclass);


--
-- Name: vet_visits id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vet_visits ALTER COLUMN id SET DEFAULT nextval('public.vet_visits_id_seq'::regclass);


--
-- Data for Name: active_storage_attachments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.active_storage_attachments (id, name, record_type, record_id, blob_id, created_at) FROM stdin;
3	image	Pet	5	3	2026-12-07 17:42:00.222793
\.


--
-- Data for Name: active_storage_blobs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.active_storage_blobs (id, key, filename, content_type, metadata, service_name, byte_size, checksum, created_at) FROM stdin;
3	vgvxj2twajfmfqipzxcwbk3vba08	WhatsApp Image 2026-12-07 at 19.40.32.jpeg	image/jpeg	{"identified":true,"analyzed":true}	local	125338	/FjlJ9BmlJhM620tbHJs5Q==	2026-12-07 17:42:00.221388
\.


--
-- Data for Name: active_storage_variant_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.active_storage_variant_records (id, blob_id, variation_digest) FROM stdin;
\.


--
-- Data for Name: ar_internal_metadata; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ar_internal_metadata (key, value, created_at, updated_at) FROM stdin;
environment	development	2026-12-04 09:22:32.692634	2026-12-04 09:22:32.692636
\.


--
-- Data for Name: medication_courses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.medication_courses (id, pet_id, medication_id, dose, frequency, start_date, end_date, notes, created_at, updated_at, vet_visit_id) FROM stdin;
1	5	2	1mls	5reizes dienā	2026-12-24	2026-12-31		2026-12-09 09:46:07.397224	2026-12-09 09:54:21.518236	8
\.


--
-- Data for Name: medications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.medications (id, name, description, created_at, updated_at) FROM stdin;
2	Antibiotikas	\N	2026-12-09 09:46:07.39286	2026-12-09 09:46:07.39286
3	bla bla	\N	2026-12-09 10:07:28.475627	2026-12-09 10:07:28.475627
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notifications (id, user_id, message, read, created_at, updated_at, pet_id, vaccination_id, vet_visit_id, medication_course_id) FROM stdin;
\.


--
-- Data for Name: pets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pets (id, user_id, name, species, breed, gender, birth_date, microchip_number, photo, created_at, updated_at) FROM stdin;
5	1	Aurora	Kaķis	Gigachad	nav norādīts	2021-05-01		\N	2026-12-07 17:18:01.114501	2026-12-07 17:42:38.459062
1	1	Uģis	Suns	Labs	tēviņš	2026-12-31	dadssa	\N	2026-12-06 16:53:05.549862	2026-12-06 17:11:46.833152
6	1	ehhhhh	Cits	bla bla	tēviņš	2026-12-07		\N	2026-12-08 11:25:46.732686	2026-12-08 11:25:52.951575
7	2	haha	Suns	sasa	tēviņš	\N	asdasdasd	\N	2026-12-08 18:14:52.460117	2026-12-08 18:14:52.460117
8	2	kakis	Kaķis	meinkuns	mātīte	2026-12-04		\N	2026-12-08 18:15:18.47179	2026-12-08 18:15:18.47179
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.schema_migrations (version) FROM stdin;
20261204090513
20261204092405
20261204092651
20261204092846
20261204093121
20261204093309
20261204093447
20261204093631
20261204093814
20261204094112
20261204202524
20261206172339
20261208172829
\.


--
-- Data for Name: system_configurations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_configurations (id, name, value, description, created_at, updated_at) FROM stdin;
1	vaccination_reminder_days	3	Dienu skaits pirms vakcinācijas, kad jānosūta atgādinājums.	2026-12-09 12:29:18.59809	2026-12-09 12:29:18.59809
2	email_notifications_enabled	true	Globālais e-pasta paziņojumu ieslēgšanas vai izslēgšanas iestatījums.	2026-12-09 12:29:18.604318	2026-12-09 12:29:18.604318
3	event_check_interval_minutes	60	Intervāls minūtēs, cik bieži pārbaudīt tuvojošos notikumus.	2026-12-09 12:29:18.607356	2026-12-09 12:29:18.607356
4	homepage_information_text	Lai veicas!	Administratora norādīts informatīvais teksts sākumlapā.	2026-12-09 12:29:18.610473	2026-12-09 12:36:06.684139
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, email, encrypted_password, remember_created_at, first_name, last_name, role, created_at, updated_at) FROM stdin;
1	barbara.tereze@gmail.com	$2a$12$cdDVrmjWh54PZMnzV6ul3.ZGgonh.3zzyPl2s/8hrSZtcQzbV43Qq	\N	Barbara Terēze	Graudiņa	owner	2026-12-06 12:28:50.001733	2026-12-06 12:28:50.001733
3	admin@petcare.lv	$2a$12$THeuI05w2EkyCuJdw9MpOOoOCMZ3gCLMhGIegn2wrq9jq8zqPn9.S	\N	Administrators	PetCare	admin	2026-12-09 10:37:58.764354	2026-12-09 10:37:58.764354
5	testa.admin@example.com	$2a$12$vgQk/MnQJuiWj2aEGqdCa.LW8LKN9q9gNXFUUr/JZTCw0kOLx9wAK	\N	Testa	Administrators	admin	2026-12-09 11:07:22.345893	2026-12-09 11:07:22.345893
2	kamrup@gmail.com	$2a$12$wA5h7tCni2hMg.GNub7Pouj8kcZIwlLPBNtbzQkc1MGcnh1Dx4LS.	\N	lalai	bkebkes	admin	2026-12-08 18:14:29.646013	2026-12-09 11:55:23.630348
\.


--
-- Data for Name: vaccinations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vaccinations (id, pet_id, vaccine_id, vaccination_date, next_vaccination_date, notes, created_at, updated_at, clinic, vet_visit_id) FROM stdin;
2	1	1	2026-12-30	\N		2026-12-08 10:44:26.627737	2026-12-08 10:44:26.627737	\N	1
4	1	2	2026-12-08	2026-12-10		2026-12-08 11:12:08.01897	2026-12-08 11:12:08.01897	\N	1
7	7	3	2026-12-10	2026-12-31		2026-12-08 18:17:19.802545	2026-12-08 18:17:19.802545	\N	6
8	7	2	2026-12-16	2026-12-31		2026-12-08 18:17:32.842189	2026-12-08 18:51:30.227375	\N	6
10	6	2	2026-12-24	2027-01-01		2026-12-09 09:39:49.359447	2026-12-09 09:39:49.359447	\N	5
\.


--
-- Data for Name: vaccines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vaccines (id, name, description, created_at, updated_at) FROM stdin;
1	Trakumsērgas vakcīna	Aizsardzība pret trakumsērgu	2026-12-08 10:38:36.433099	2026-12-08 10:38:36.433099
2	Kombinētā vakcīna	Aizsardzība pret vairākām infekcijas slimībām	2026-12-08 10:38:36.448868	2026-12-08 10:38:36.448868
3	Leikēmijas vakcīna	Aizsardzība pret kaķu leikēmiju	2026-12-08 10:38:36.45395	2026-12-08 10:38:36.45395
4	Parvovīrusa vakcīna	Aizsardzība pret parvovīrusu	2026-12-08 10:38:36.471552	2026-12-08 10:38:36.471552
\.


--
-- Data for Name: vet_visits; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vet_visits (id, pet_id, visit_date, veterinarian, clinic, diagnosis, treatment, notes, created_at, updated_at) FROM stdin;
1	1	2026-11-08	Dr. Kalniņš	Veterinārā klīnika	Profilaktiskā apskate	\N	Regulāra veselības pārbaude	2026-12-08 10:39:31.677369	2026-12-08 10:39:31.677369
3	5	2026-12-07	sassdasd	asdasdas				2026-12-08 17:02:59.798154	2026-12-08 17:02:59.798154
4	5	2026-12-01	dasdasda	sdasdas				2026-12-08 17:03:39.04917	2026-12-08 17:03:39.04917
5	6	2026-12-07	dasdasda	sdasdas	dfgdfgdfgd	dgfgdfgdfgfgaaaaaaaaaaaaaaaaaa		2026-12-08 17:36:02.549838	2026-12-08 18:05:18.331412
6	7	2026-12-23	xdcdfsdf	dsfsdfsdfsdddddddddddddddddddddddddddddd	fdfsdf	dfsfdsd	sfsfd	2026-12-08 18:16:44.103521	2026-12-08 18:16:44.103521
7	8	2026-12-02	sdfsdfsdfs	dsdfsdfsdf	dsfsdfsdf	sdfsdfsd	fsdfsdf	2026-12-08 18:16:57.551165	2026-12-08 18:16:57.551165
8	5	2026-12-24	dfsdfsdf	fdfdfdfd	fdsdsfd			2026-12-09 09:39:21.937737	2026-12-09 09:39:21.937737
\.


--
-- Name: active_storage_attachments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.active_storage_attachments_id_seq', 3, true);


--
-- Name: active_storage_blobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.active_storage_blobs_id_seq', 3, true);


--
-- Name: active_storage_variant_records_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.active_storage_variant_records_id_seq', 1, false);


--
-- Name: medication_courses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.medication_courses_id_seq', 2, true);


--
-- Name: medications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.medications_id_seq', 3, true);


--
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notifications_id_seq', 2, true);


--
-- Name: pets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pets_id_seq', 9, true);


--
-- Name: system_configurations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_configurations_id_seq', 4, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 5, true);


--
-- Name: vaccinations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vaccinations_id_seq', 10, true);


--
-- Name: vaccines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vaccines_id_seq', 4, true);


--
-- Name: vet_visits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vet_visits_id_seq', 8, true);


--
-- Name: active_storage_attachments active_storage_attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_attachments
    ADD CONSTRAINT active_storage_attachments_pkey PRIMARY KEY (id);


--
-- Name: active_storage_blobs active_storage_blobs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_blobs
    ADD CONSTRAINT active_storage_blobs_pkey PRIMARY KEY (id);


--
-- Name: active_storage_variant_records active_storage_variant_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_variant_records
    ADD CONSTRAINT active_storage_variant_records_pkey PRIMARY KEY (id);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: medication_courses medication_courses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_courses
    ADD CONSTRAINT medication_courses_pkey PRIMARY KEY (id);


--
-- Name: medications medications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medications
    ADD CONSTRAINT medications_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: pets pets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets
    ADD CONSTRAINT pets_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: system_configurations system_configurations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_configurations
    ADD CONSTRAINT system_configurations_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: vaccinations vaccinations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations
    ADD CONSTRAINT vaccinations_pkey PRIMARY KEY (id);


--
-- Name: vaccines vaccines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccines
    ADD CONSTRAINT vaccines_pkey PRIMARY KEY (id);


--
-- Name: vet_visits vet_visits_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vet_visits
    ADD CONSTRAINT vet_visits_pkey PRIMARY KEY (id);


--
-- Name: index_active_storage_attachments_on_blob_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_active_storage_attachments_on_blob_id ON public.active_storage_attachments USING btree (blob_id);


--
-- Name: index_active_storage_attachments_uniqueness; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX index_active_storage_attachments_uniqueness ON public.active_storage_attachments USING btree (record_type, record_id, name, blob_id);


--
-- Name: index_active_storage_blobs_on_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX index_active_storage_blobs_on_key ON public.active_storage_blobs USING btree (key);


--
-- Name: index_active_storage_variant_records_uniqueness; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX index_active_storage_variant_records_uniqueness ON public.active_storage_variant_records USING btree (blob_id, variation_digest);


--
-- Name: index_medication_courses_on_medication_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_medication_courses_on_medication_id ON public.medication_courses USING btree (medication_id);


--
-- Name: index_medication_courses_on_pet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_medication_courses_on_pet_id ON public.medication_courses USING btree (pet_id);


--
-- Name: index_notifications_on_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_notifications_on_user_id ON public.notifications USING btree (user_id);


--
-- Name: index_pets_on_unique_microchip_number; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX index_pets_on_unique_microchip_number ON public.pets USING btree (microchip_number) WHERE ((microchip_number IS NOT NULL) AND (microchip_number <> ''::text));


--
-- Name: index_pets_on_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_pets_on_user_id ON public.pets USING btree (user_id);


--
-- Name: index_system_configurations_on_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX index_system_configurations_on_name ON public.system_configurations USING btree (name);


--
-- Name: index_users_on_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX index_users_on_email ON public.users USING btree (email);


--
-- Name: index_vaccinations_on_pet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_vaccinations_on_pet_id ON public.vaccinations USING btree (pet_id);


--
-- Name: index_vaccinations_on_vaccine_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_vaccinations_on_vaccine_id ON public.vaccinations USING btree (vaccine_id);


--
-- Name: index_vet_visits_on_pet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX index_vet_visits_on_pet_id ON public.vet_visits USING btree (pet_id);


--
-- Name: medication_courses fk_medication_courses_vet_visits; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_courses
    ADD CONSTRAINT fk_medication_courses_vet_visits FOREIGN KEY (vet_visit_id) REFERENCES public.vet_visits(id) ON DELETE SET NULL;


--
-- Name: notifications fk_notifications_medication_courses; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notifications_medication_courses FOREIGN KEY (medication_course_id) REFERENCES public.medication_courses(id) ON DELETE SET NULL;


--
-- Name: notifications fk_notifications_pets; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notifications_pets FOREIGN KEY (pet_id) REFERENCES public.pets(id) ON DELETE SET NULL;


--
-- Name: notifications fk_notifications_vaccinations; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notifications_vaccinations FOREIGN KEY (vaccination_id) REFERENCES public.vaccinations(id) ON DELETE SET NULL;


--
-- Name: notifications fk_notifications_vet_visits; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_notifications_vet_visits FOREIGN KEY (vet_visit_id) REFERENCES public.vet_visits(id) ON DELETE SET NULL;


--
-- Name: pets fk_rails_0fa4bae6b1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets
    ADD CONSTRAINT fk_rails_0fa4bae6b1 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: vet_visits fk_rails_127e0c3b5e; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vet_visits
    ADD CONSTRAINT fk_rails_127e0c3b5e FOREIGN KEY (pet_id) REFERENCES public.pets(id);


--
-- Name: medication_courses fk_rails_32cc5db89b; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_courses
    ADD CONSTRAINT fk_rails_32cc5db89b FOREIGN KEY (pet_id) REFERENCES public.pets(id);


--
-- Name: vaccinations fk_rails_7a3e8824e1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations
    ADD CONSTRAINT fk_rails_7a3e8824e1 FOREIGN KEY (pet_id) REFERENCES public.pets(id);


--
-- Name: medication_courses fk_rails_7f6564d6e1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medication_courses
    ADD CONSTRAINT fk_rails_7f6564d6e1 FOREIGN KEY (medication_id) REFERENCES public.medications(id);


--
-- Name: active_storage_variant_records fk_rails_993965df05; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_variant_records
    ADD CONSTRAINT fk_rails_993965df05 FOREIGN KEY (blob_id) REFERENCES public.active_storage_blobs(id);


--
-- Name: notifications fk_rails_b080fb4855; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT fk_rails_b080fb4855 FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: active_storage_attachments fk_rails_c3b3935057; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.active_storage_attachments
    ADD CONSTRAINT fk_rails_c3b3935057 FOREIGN KEY (blob_id) REFERENCES public.active_storage_blobs(id);


--
-- Name: vaccinations fk_rails_f289245063; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations
    ADD CONSTRAINT fk_rails_f289245063 FOREIGN KEY (vaccine_id) REFERENCES public.vaccines(id);


--
-- Name: vaccinations fk_vaccinations_vet_visits; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations
    ADD CONSTRAINT fk_vaccinations_vet_visits FOREIGN KEY (vet_visit_id) REFERENCES public.vet_visits(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict djnbuq6pmCF9VJUJxuJeWe0q1UqZkEPdC32W1NaMMByLme71Ru8jR6jssqqXfd0

