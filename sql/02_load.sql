INSERT INTO countries (country_code, country_name) VALUES
    ('AT', 'Austria'),     ('BE', 'Belgium'),        ('BG', 'Bulgaria'),
    ('CH', 'Switzerland'), ('CY', 'Cyprus'),         ('DE', 'Germany'),
    ('EE', 'Estonia'),     ('ES', 'Spain'),          ('FI', 'Finland'),
    ('FR', 'France'),      ('GB', 'United Kingdom'), ('GR', 'Greece'),
    ('HR', 'Croatia'),     ('HU', 'Hungary'),        ('IE', 'Ireland'),
    ('IL', 'Israel'),      ('IS', 'Iceland'),        ('IT', 'Italy'),
    ('LT', 'Lithuania'),   ('LV', 'Latvia'),         ('ME', 'Montenegro'),
    ('NL', 'Netherlands'), ('NO', 'Norway'),         ('PL', 'Poland'),
    ('PT', 'Portugal'),    ('RS', 'Serbia'),         ('SE', 'Sweden'),
    ('SI', 'Slovenia'),    ('SK', 'Slovakia'),       ('UA', 'Ukraine');

\copy respondents FROM 'output/cleaned.csv' WITH (FORMAT csv, HEADER true)