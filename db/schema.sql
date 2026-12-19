CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE account (
    account_id bigint GENERATED ALWAYS AS IDENTITY,
    email text NOT NULL,
    first_name text NOT NULL,
    last_name text,
    bio text,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_account PRIMARY KEY (account_id),
    CONSTRAINT uq_account_email UNIQUE (email),
    CONSTRAINT ck_account_email CHECK (length(email) <= 320 AND email = lower(email) AND email ~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$'),
    CONSTRAINT ck_account_first_name CHECK (length(btrim(first_name)) BETWEEN 1 AND 100),
    CONSTRAINT ck_account_last_name CHECK (last_name IS NULL OR length(btrim(last_name)) BETWEEN 1 AND 100),
    CONSTRAINT ck_account_bio CHECK (bio IS NULL OR length(bio) <= 1000)
);

CREATE TABLE pet (
    pet_id bigint GENERATED ALWAYS AS IDENTITY,
    account_id bigint NOT NULL,
    name text NOT NULL,
    species text NOT NULL,
    age_months smallint,
    bio text,
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_pet PRIMARY KEY (pet_id),
    CONSTRAINT ck_pet_name CHECK (length(btrim(name)) BETWEEN 1 AND 100),
    CONSTRAINT ck_pet_species CHECK (species IN ('cat', 'dog', 'rabbit')),
    CONSTRAINT ck_pet_age CHECK (age_months BETWEEN 0 AND 360),
    CONSTRAINT ck_pet_bio CHECK (bio IS NULL OR length(bio) <= 1000),
    CONSTRAINT fk_pet_account FOREIGN KEY (account_id) REFERENCES account (account_id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE pet_photo (
    pet_photo_id bigint GENERATED ALWAYS AS IDENTITY,
    pet_id bigint NOT NULL,
    url text NOT NULL,
    sort_order smallint NOT NULL,
    caption text,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_pet_photo PRIMARY KEY (pet_photo_id),
    CONSTRAINT uq_pet_photo_order UNIQUE (pet_id, sort_order),
    CONSTRAINT uq_pet_photo_url UNIQUE (pet_id, url),
    CONSTRAINT ck_pet_photo_url CHECK (length(url) <= 2048 AND url ~ '^https://[^[:space:]]+$'),
    CONSTRAINT ck_pet_photo_sort_order CHECK (sort_order > 0),
    CONSTRAINT ck_pet_photo_caption CHECK (caption IS NULL OR length(caption) <= 200),
    CONSTRAINT fk_pet_photo_pet FOREIGN KEY (pet_id) REFERENCES pet (pet_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE swipe (
    swipe_id bigint GENERATED ALWAYS AS IDENTITY,
    account_id bigint NOT NULL,
    pet_id bigint NOT NULL,
    direction text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_swipe PRIMARY KEY (swipe_id),
    CONSTRAINT uq_swipe_account_pet UNIQUE (account_id, pet_id),
    CONSTRAINT ck_swipe_direction CHECK (direction IN ('like', 'dislike')),
    CONSTRAINT fk_swipe_account FOREIGN KEY (account_id) REFERENCES account (account_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_swipe_pet FOREIGN KEY (pet_id) REFERENCES pet (pet_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE meeting (
    meeting_id bigint GENERATED ALWAYS AS IDENTITY,
    account_id bigint NOT NULL,
    pet_id bigint NOT NULL,
    period tstzrange NOT NULL,
    status text NOT NULL DEFAULT 'scheduled',
    location text NOT NULL,
    notes text,
    created_at timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT pk_meeting PRIMARY KEY (meeting_id),
    CONSTRAINT uq_meeting_account_pet_period UNIQUE (account_id, pet_id, period),
    CONSTRAINT ck_meeting_period CHECK (NOT isempty(period) AND NOT lower_inf(period) AND NOT upper_inf(period) AND lower_inc(period) AND NOT upper_inc(period) AND upper(period) - lower(period) BETWEEN interval '15 minutes' AND interval '2 hours'),
    CONSTRAINT ck_meeting_status CHECK (status IN ('scheduled', 'completed', 'cancelled')),
    CONSTRAINT ck_meeting_location CHECK (length(btrim(location)) BETWEEN 1 AND 200),
    CONSTRAINT ck_meeting_notes CHECK (notes IS NULL OR length(notes) <= 1000),
    CONSTRAINT fk_meeting_account FOREIGN KEY (account_id) REFERENCES account (account_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_meeting_pet FOREIGN KEY (pet_id) REFERENCES pet (pet_id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ex_meeting_pet_period EXCLUDE USING gist (pet_id WITH =, period WITH &&) WHERE (status <> 'cancelled'),
    CONSTRAINT ex_meeting_account_period EXCLUDE USING gist (account_id WITH =, period WITH &&) WHERE (status <> 'cancelled')
);

-- B-tree FK indexes: UNIQUE already covers pet_photo.pet_id, swipe.account_id and meeting.account_id.
-- Partial GiST indexes do not cover cancelled meetings, so pet_id needs a full index.
CREATE INDEX ix_pet_account ON pet (account_id);
CREATE INDEX ix_swipe_pet ON swipe (pet_id);
CREATE INDEX ix_meeting_pet ON meeting (pet_id);
CREATE INDEX ix_pet_active_species_age ON pet (species, age_months, pet_id) WHERE is_active;
