--
-- PostgreSQL database dump
--

\restrict v9vP4oAIx86xNn1IWlHWQuwnkbUXqEj0Q06cwj2ZA0CKzGrU7lJZELmfXh3OUA4

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ir_codes; Type: TABLE; Schema: public; Owner: tarantula_admin
--

CREATE TABLE public.ir_codes (
    id integer NOT NULL,
    device text NOT NULL,
    action text NOT NULL,
    code text NOT NULL
);


ALTER TABLE public.ir_codes OWNER TO tarantula_admin;

--
-- Name: ir_codes_id_seq; Type: SEQUENCE; Schema: public; Owner: tarantula_admin
--

ALTER TABLE public.ir_codes ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.ir_codes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: plugs; Type: TABLE; Schema: public; Owner: tarantula_admin
--

CREATE TABLE public.plugs (
    id integer NOT NULL,
    ip inet NOT NULL,
    active boolean DEFAULT true NOT NULL,
    name text
);


ALTER TABLE public.plugs OWNER TO tarantula_admin;

--
-- Name: plugs_id_seq; Type: SEQUENCE; Schema: public; Owner: tarantula_admin
--

ALTER TABLE public.plugs ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.plugs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: remote_button_codes; Type: TABLE; Schema: public; Owner: tarantula_admin
--

CREATE TABLE public.remote_button_codes (
    id integer NOT NULL,
    button_id integer NOT NULL,
    ir_code_id integer NOT NULL
);


ALTER TABLE public.remote_button_codes OWNER TO tarantula_admin;

--
-- Name: remote_button_codes_id_seq; Type: SEQUENCE; Schema: public; Owner: tarantula_admin
--

ALTER TABLE public.remote_button_codes ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.remote_button_codes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: remote_buttons; Type: TABLE; Schema: public; Owner: tarantula_admin
--

CREATE TABLE public.remote_buttons (
    id integer NOT NULL,
    name text NOT NULL
);


ALTER TABLE public.remote_buttons OWNER TO tarantula_admin;

--
-- Name: remote_buttons_id_seq; Type: SEQUENCE; Schema: public; Owner: tarantula_admin
--

ALTER TABLE public.remote_buttons ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.remote_buttons_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: ir_codes; Type: TABLE DATA; Schema: public; Owner: tarantula_admin
--

COPY public.ir_codes (id, device, action, code) FROM stdin;
1	tv	power	JgDSAJSVETgSOBI4ERQRFBETEhMSExI4ETkROBITEhMSExEUERQRFBE4EhMSExITERQRFBEUETgSExI4ETkROBI4ETkROBMABgOVlBM2FDYUNhMSEhITEhMSExITNxM2FDYUERMSEhMSExITEhITNxQRExISExITEhITEhM3ExISOBM2FDYTNxM2FDYUAAYBlpMUNRQ2FDYUERMSExEUERQRFDYUNRQ2FBEUERQRFBETEhMRFDYUERQRFBETEhMRFBEUNhQRFDUUNhQ2FDUUNhQ2FAANBQAAAAAAAA==
2	tv	source	JgDSAJaTEzcTNhQ2FBETEhMSExITERQ2FDYTNxMRFBEUERQRFBETNxMSExEUERQRFBEUERMSExITNhQ2FDYTNhQ2FDYTNhQABgKWkxQ2FDYTNhQRFBEUERMSExITNhQ2FDYTEhMRFBEUERQRFDYTEhMRFBEUERQRFBEUERMSEzYUNhQ2EzYUNhQ2FDUUAAYClpMTNhQ2FDYTEhMSExEUERQRFDQVNhQ2FBEUERQRExITEhM2FBEUERQRExITERQRFBEUERQ2EzYUNhQ2EzYUNhQ2FAANBQAAAAAAAA==
3	speaker	power	JgBYAAABKJIUERQRFBEUERQRFBEUERQRFDYUNhQ2FDUVNRU1FDYUNhQRFBEUERQRFBEUERQ2FBEUNhQ1FTUVNRQ2FDYUERQ2FAAFFQABKEgUAAxMAAEpSBQADQU=
4	speaker	vol_up	JgBQAAABKZEUERQRFBEUERQRFBEUERQRFDYUNhQ2FDYUNRU1FTUUNhQ2FBEUERQRFBEUERQ2FBEUERQ2FDUVNRU1FDYUERQ2FAAFFQABKEgUAA0FAAAAAAAAAAA=
5	speaker	vol_down	JgBQAAABKJEVEBQRFBEVEBQRFRAVEBUQFTUUNhQ2FDYUNRU1FTUUNhQ2FBEUNhQRFBEUERQ1FREUERQ1FRAVNRQ2FDYUERQ2FAAFFQABKEgUAA0FAAAAAAAAAAA=
6	speaker	mute	JgBYAAABKJIUERQRFBEUERQRFBEUERQRFDYUNhQ2FDYUNhQ1FTUVNRQRFRAVEBU1FBEUERQ2FBEUNhQ2FDYUERQ2FDYUERQ1FQAFFQABKUgUAAxNAAEoSBUADQU=
7	hdmi_switch	1	JgBYAAABKJQSFBIUEhQSExMTFRETExM2EzcUNRQ1FTUUNRQ1FDUVERURFTUVERQRFhAVERURFREUNRURFTUUNRQ1FDUUNhQ1EgAFDwABJ0oSAAxLAAEqSBMADQU=
8	hdmi_switch	2	JgBYAAABKZQSFBIUEhQSFBIUEhMTExM3EjcSNxM3EjcSNxM3EjcSFBIUEhQSNxIUEhQSFBIUEhQSNxI3ExMTNxI3EjcSNxM3EgAFDgABKEkTAAxNAAEmShMADQU=
9	hdmi_switch	3	JgBYAAABKJQUEhIUFBIUEhQSFBIUEhQ1FDUVNRQ1FDUVNRQ1FDUVERU1FBIUNRQSFBIUEhQSFREUEhQ1FREVNRU0FDUVNRU0FQAFDAABJ0oSAAxOAAEqSBQADQU=
10	hdmi_switch	4	JgBgAAABKJQSFBIUEhQSFBIUEhQSFBI3EjUUNxM3EjcSNxM3EjcSFBIUEjcSNxMTExMSFBMTExMTNhMTEhQSNxM3EzYTNhQ1FAAFDQABJ0oTAAxMAAEnShMADEwAASdKEwANBQAAAAAAAAAA
11	hdmi_switch	5	JgBYAAABKpIUEhQSFBIUEhQRFREVERU1FDUUNRU0FTUUNRU0FTUUEhQSFBIUERU1FBIUEhQSFBIUNRQ1FTQVERU1FDUVNBU1FAAFDAABKUkTAAxMAAEoSRQADQU=
\.


--
-- Data for Name: plugs; Type: TABLE DATA; Schema: public; Owner: tarantula_admin
--

COPY public.plugs (id, ip, active, name) FROM stdin;
1	192.168.50.100	t	🚨 Goal!
2	192.168.50.196	t	🛋️ Living Room Lamp 1
3	192.168.50.190	t	🛋️ Living Room Lamp 2
4	192.168.50.199	t	🛏️ Bedroom Lamp
5	192.168.50.178	t	🎄 Tree Lights
6	192.168.50.242	t	🎅 Gingerbread Man
7	192.168.50.200	t	🎅 Front Lights
\.


--
-- Data for Name: remote_button_codes; Type: TABLE DATA; Schema: public; Owner: tarantula_admin
--

COPY public.remote_button_codes (id, button_id, ir_code_id) FROM stdin;
1	1	1
2	1	3
3	2	2
4	3	4
5	4	5
6	5	7
7	6	8
8	7	9
9	8	10
10	9	11
11	10	6
\.


--
-- Data for Name: remote_buttons; Type: TABLE DATA; Schema: public; Owner: tarantula_admin
--

COPY public.remote_buttons (id, name) FROM stdin;
1	power
2	source
3	➕ 🔊
4	➖ 🔉
5	1 - chromecast
6	2 - retropie
7	3 - N64
8	4 - streamer
9	5 - googletv
10	🔇
\.


--
-- Name: ir_codes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: tarantula_admin
--

SELECT pg_catalog.setval('public.ir_codes_id_seq', 11, true);


--
-- Name: plugs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: tarantula_admin
--

SELECT pg_catalog.setval('public.plugs_id_seq', 7, true);


--
-- Name: remote_button_codes_id_seq; Type: SEQUENCE SET; Schema: public; Owner: tarantula_admin
--

SELECT pg_catalog.setval('public.remote_button_codes_id_seq', 11, true);


--
-- Name: remote_buttons_id_seq; Type: SEQUENCE SET; Schema: public; Owner: tarantula_admin
--

SELECT pg_catalog.setval('public.remote_buttons_id_seq', 10, true);


--
-- Name: ir_codes ir_codes_device_action_key; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.ir_codes
    ADD CONSTRAINT ir_codes_device_action_key UNIQUE (device, action);


--
-- Name: ir_codes ir_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.ir_codes
    ADD CONSTRAINT ir_codes_pkey PRIMARY KEY (id);


--
-- Name: plugs plugs_ip_key; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.plugs
    ADD CONSTRAINT plugs_ip_key UNIQUE (ip);


--
-- Name: plugs plugs_pkey; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.plugs
    ADD CONSTRAINT plugs_pkey PRIMARY KEY (id);


--
-- Name: remote_button_codes remote_button_codes_button_id_ir_code_id_key; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.remote_button_codes
    ADD CONSTRAINT remote_button_codes_button_id_ir_code_id_key UNIQUE (button_id, ir_code_id);


--
-- Name: remote_button_codes remote_button_codes_pkey; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.remote_button_codes
    ADD CONSTRAINT remote_button_codes_pkey PRIMARY KEY (id);


--
-- Name: remote_buttons remote_buttons_name_key; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.remote_buttons
    ADD CONSTRAINT remote_buttons_name_key UNIQUE (name);


--
-- Name: remote_buttons remote_buttons_pkey; Type: CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.remote_buttons
    ADD CONSTRAINT remote_buttons_pkey PRIMARY KEY (id);


--
-- Name: remote_button_codes remote_button_codes_button_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.remote_button_codes
    ADD CONSTRAINT remote_button_codes_button_id_fkey FOREIGN KEY (button_id) REFERENCES public.remote_buttons(id) ON DELETE CASCADE;


--
-- Name: remote_button_codes remote_button_codes_ir_code_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: tarantula_admin
--

ALTER TABLE ONLY public.remote_button_codes
    ADD CONSTRAINT remote_button_codes_ir_code_id_fkey FOREIGN KEY (ir_code_id) REFERENCES public.ir_codes(id) ON DELETE RESTRICT;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT USAGE ON SCHEMA public TO tarantula_app;


--
-- Name: TABLE ir_codes; Type: ACL; Schema: public; Owner: tarantula_admin
--

GRANT SELECT ON TABLE public.ir_codes TO tarantula_app;


--
-- Name: TABLE plugs; Type: ACL; Schema: public; Owner: tarantula_admin
--

GRANT SELECT,UPDATE ON TABLE public.plugs TO tarantula_app;


--
-- Name: TABLE remote_button_codes; Type: ACL; Schema: public; Owner: tarantula_admin
--

GRANT SELECT ON TABLE public.remote_button_codes TO tarantula_app;


--
-- Name: TABLE remote_buttons; Type: ACL; Schema: public; Owner: tarantula_admin
--

GRANT SELECT ON TABLE public.remote_buttons TO tarantula_app;


--
-- PostgreSQL database dump complete
--

\unrestrict v9vP4oAIx86xNn1IWlHWQuwnkbUXqEj0Q06cwj2ZA0CKzGrU7lJZELmfXh3OUA4

