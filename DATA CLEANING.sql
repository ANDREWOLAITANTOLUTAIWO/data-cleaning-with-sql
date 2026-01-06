-- DATA CLEANING

-- WE ARE GOING TO 
-- 1. Remove duplicates
-- 2. Standardize the data
-- 3. Convert text to date
-- 4. Remove null and blank values
-- 5. Remove unwanted columns

SELECT *
FROM layoffs;

SELECT *
FROM layoffs_stagging;

INSERT layoffs_stagging
SELECT *
FROM layoffs;

-- REMOVE DUPLICATES

SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
stage, country, funds_raised_millions) AS row_num
FROM layoffs_stagging;

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
stage, country, funds_raised_millions) AS row_num
FROM layoffs_stagging
)
SELECT *
FROM duplicate_cte
WHERE row_num >1;


CREATE TABLE `layoffs_stagging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO layoffs_stagging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, 
stage, country, funds_raised_millions) AS row_num
FROM layoffs_stagging;

SELECT *
FROM layoffs_stagging2
WHERE row_num > 1;

DELETE
FROM layoffs_stagging2
WHERE row_num > 1;


-- STANDARDIZE DATA

SELECT *
FROM layoffs_stagging;


SELECT company, TRIM(company)
FROM layoffs_stagging2;

UPDATE layoffs_stagging2
SET company = TRIM(company);

SELECT DISTINCT industry
FROM layoffs_stagging2
ORDER BY 1;

UPDATE layoffs_stagging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';


SELECT country
FROM layoffs_stagging2; 

SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_stagging2
ORDER BY 1;

UPDATE layoffs_stagging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%'; 

-- CONVERT TEXT TO DATE

SELECT `date`,
str_to_date(`date`, '%m/%d/%Y')
from layoffs_stagging2;

UPDATE layoffs_stagging2
SET `date` = str_to_date(`date`, '%m/%d/%Y');

SELECT `date`
from layoffs_stagging2;

ALTER TABLE layoffs_stagging2
MODIFY COLUMN `date` DATE;

-- REMOVE NULLS AND BLANK VALUES

SELECT *
FROM layoffs_stagging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

SELECT *
FROM layoffs_stagging2
WHERE total_laid_off IS NULL
OR industry = '';

update layoffs_stagging2
set industry = null
where industry = '';

select t1.industry, t2.industry
from layoffs_stagging2 t1
join layoffs_stagging2 t2
	on t1.company = t2.company
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;

update layoffs_stagging2 t1
join layoffs_stagging2 t2
	on t1.company = t2.company
set t1.industry =t2.industry
where t1.industry is null
and t2.industry is not null;

select *
from layoffs_stagging2
where company = 'Airbnb';

-- SINCE total_laid_off AND percentage_laid_off COLUMNS ARE BLANK
-- IT IS LIKELY THOSE COMPANIES DID NOT DO ANY LAYOFF IN THE DATE
-- THEREFORE WE ARE GOING TO DELETE THOSE RECORDS

SELECT *
FROM layoffs_stagging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE
FROM layoffs_stagging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- SINCE num-row COLUMN IS NO LONGER NEEDED, WE DELETE IT

ALTER TABLE layoffs_stagging2
DROP COLUMN row_num;

select *
from layoffs_stagging2;

-- NOTE: THE NULL IN total_laid_off AND percentage_laid_off CANNOT BE REPLACED
-- WITH VALUES BECAUSE WE ARE NOT GIVEN ENOUGH DATA TO REPLACE THEM
-- WE ARE NOT GIVEN total_nom_of_staff FOR EXAMPLE
