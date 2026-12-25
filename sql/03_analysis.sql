-- 1. Загальна картина

SELECT
    count(respondent_id) as respondents,
    count(DISTINCT country_code) as countries,
    round(avg(life_satisfaction), 2) as simple_avg,
    round((sum(life_satisfaction * weight_europe) / sum(weight_europe))::numeric, 2) as weighted_avg
FROM respondents
WHERE life_satisfaction IS NOT NULL;

-- 2. Рейтинг країн

SELECT
    c.country_name as country,
    count(r.respondent_id) as respondents,
    round((sum(r.life_satisfaction * r.weight_country) / sum(r.weight_country))::numeric, 2) as avg_satisfaction
FROM respondents r
JOIN countries c ON c.country_code = r.country_code
WHERE r.life_satisfaction IS NOT NULL
GROUP BY c.country_name
ORDER BY avg_satisfaction DESC;

-- 3. Достаток

SELECT
    income_feeling,
    CASE income_feeling
        WHEN 1 THEN 'Living comfortably'
        WHEN 2 THEN 'Coping'
        WHEN 3 THEN 'Difficult'
        WHEN 4 THEN 'Very difficult'
    END AS income_label,
    count(*) as respondents,
    round((sum(life_satisfaction * weight_europe) / sum(weight_europe))::numeric, 2) as avg_satisfaction
FROM respondents
WHERE life_satisfaction IS NOT NULL AND income_feeling IS NOT NULL
GROUP BY income_feeling
ORDER BY income_feeling;


-- 4. Здоров'я

SELECT
    health,
    CASE health
        WHEN 1 THEN 'Very good'
        WHEN 2 THEN 'Good'
        WHEN 3 THEN 'Fair'
        WHEN 4 THEN 'Bad'
        WHEN 5 THEN 'Very bad'
    END AS health_label,
    count(*) as respondents,
    round((sum(life_satisfaction * weight_europe) / sum(weight_europe))::numeric, 2) as avg_satisfaction
FROM respondents
WHERE life_satisfaction IS NOT NULL AND health IS NOT NULL
GROUP BY health
ORDER BY health;

-- 5. Місце країни та відхилення від середнього

WITH country_avg AS (
    SELECT
        c.country_name as country,
        (sum(r.life_satisfaction * r.weight_country) / sum(r.weight_country))::numeric as avg_satisfaction
    FROM countries c
    JOIN respondents r ON r.country_code = c.country_code
    WHERE r.life_satisfaction IS NOT NULL
    GROUP BY country
)
SELECT
    RANK() OVER (ORDER BY avg_satisfaction DESC) as place,
    country,
    round(avg_satisfaction, 2) as avg_satisfaction,
    round(avg_satisfaction - avg(avg_satisfaction) OVER (), 2) as diff_from_avg
FROM country_avg
ORDER BY place;


-- 6. Розрив за статком усередині країни

WITH income_gap AS (
    SELECT
        c.country_name,
        count(*) FILTER (WHERE r.income_feeling = 1 OR r.income_feeling = 2) as easy_cnt,
        count(*) FILTER (WHERE r.income_feeling = 3 OR r.income_feeling = 4) as hard_cnt,
        (sum(r.life_satisfaction * r.weight_country) FILTER (WHERE r.income_feeling = 1 OR r.income_feeling = 2) / sum(r.weight_country) FILTER (WHERE r.income_feeling = 1 OR r.income_feeling = 2))::numeric as avg_easy,
        (sum(r.life_satisfaction * r.weight_country) FILTER (WHERE r.income_feeling = 3 OR r.income_feeling = 4) / sum(r.weight_country) FILTER (WHERE r.income_feeling = 3 OR r.income_feeling = 4))::numeric as avg_hard
    FROM countries c
    JOIN respondents r ON r.country_code = c.country_code
    WHERE r.life_satisfaction IS NOT NULL
    GROUP BY 1
)
SELECT
    country_name,
    easy_cnt,
    hard_cnt,
    round(avg_easy, 2) as avg_easy,
    round(avg_hard, 2) as avg_hard,
    round(avg_easy - avg_hard, 2) as gap
FROM income_gap
ORDER BY gap DESC;

-- 7. Довіра до людей

SELECT
    CASE
        WHEN social_trust <= 3 THEN 'Low (0-3)'
        WHEN social_trust <= 6 THEN 'Medium (4-6)'
        WHEN social_trust <= 10 THEN 'High (7-10)'
    END AS trust_group,
    count(*) as respondents,
    round((sum(life_satisfaction * weight_europe) / sum(weight_europe))::numeric, 2) as avg_satisfaction
FROM respondents
WHERE life_satisfaction IS NOT NULL AND social_trust IS NOT NULL
GROUP BY trust_group
ORDER BY min(social_trust)