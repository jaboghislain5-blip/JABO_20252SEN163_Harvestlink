/*
    Student: JABO Ghislain
    Student ID: 20252SEN163
    Group: I
    Project: HarvestLink Rwanda
    Course: INSY 8311 - Database Development with PL/SQL
    Phase VI: Load January 2027 Public Holidays
*/

-- 1. New Year's Day - Friday, 01 January 2027
INSERT INTO holidays (
    holiday_date,
    holiday_name,
    description,
    created_by
)
SELECT
    DATE '2027-01-01',
    'New Year''s Day',
    'Official public holiday in Rwanda.',
    USER
FROM dual
WHERE NOT EXISTS (
    SELECT 1
    FROM holidays
    WHERE holiday_date = DATE '2027-01-01'
      AND holiday_name = 'New Year''s Day'
);

-- 2. Day after New Year's Day - Saturday, 02 January 2027
INSERT INTO holidays (
    holiday_date,
    holiday_name,
    description,
    created_by
)
SELECT
    DATE '2027-01-02',
    'Day after New Year''s Day',
    'Official public holiday in Rwanda.',
    USER
FROM dual
WHERE NOT EXISTS (
    SELECT 1
    FROM holidays
    WHERE holiday_date = DATE '2027-01-02'
      AND holiday_name = 'Day after New Year''s Day'
);

-- 3. Observed holiday - Monday, 04 January 2027
INSERT INTO holidays (
    holiday_date,
    holiday_name,
    description,
    created_by
)
SELECT
    DATE '2027-01-04',
    'Day after New Year''s Day - Observed',
    'Observed public holiday because 02 January 2027 falls on Saturday.',
    USER
FROM dual
WHERE NOT EXISTS (
    SELECT 1
    FROM holidays
    WHERE holiday_date = DATE '2027-01-04'
      AND holiday_name = 'Day after New Year''s Day - Observed'
);

COMMIT;

-- Verify the January 2027 holiday records
SELECT
    holiday_id,
    TO_CHAR(holiday_date, 'YYYY-MM-DD') AS holiday_date,
    holiday_name,
    description,
    created_by
FROM holidays
WHERE holiday_date >= DATE '2027-01-01'
  AND holiday_date < DATE '2027-02-01'
ORDER BY holiday_date;