DROP TABLE IF EXISTS respondents;
DROP TABLE IF EXISTS countries;

CREATE TABLE countries (
    country_code TEXT PRIMARY KEY,
    country_name TEXT NOT NULL
);

CREATE TABLE respondents (
    country_code TEXT NOT NULL REFERENCES countries (country_code),
    respondent_id INTEGER NOT NULL,
    life_satisfaction SMALLINT CHECK (life_satisfaction BETWEEN 0 AND 10),
    income_feeling SMALLINT CHECK (income_feeling BETWEEN 1 AND 4),
    health SMALLINT CHECK (health BETWEEN 1 AND 5),
    social_trust SMALLINT CHECK (social_trust BETWEEN 0 AND 10),
    age SMALLINT,
    gender SMALLINT CHECK (gender IN (1, 2)),
    education SMALLINT CHECK (education BETWEEN 1 AND 7),
    weight_country DOUBLE PRECISION NOT NULL,
    weight_europe DOUBLE PRECISION NOT NULL,
    PRIMARY KEY (country_code, respondent_id)
);