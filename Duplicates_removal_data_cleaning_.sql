-- STEP 1: Create and populate layoffs_staging
DROP TABLE IF EXISTS layoffs_staging;

CREATE TABLE layoffs_staging LIKE layoffs;

INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

SELECT COUNT(*) FROM layoffs_staging;


-- STEP 2: Inspect duplicates with a CTE (read-only, cannot delete from this)
WITH duplicate_cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY company,
                            location,
                            total_laid_off,
                            `date`,
                            percentage_laid_off,
                            industry,
                            source,
                            stage,
                            funds_raised,
                            country,
                            date_added
           ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;


-- STEP 3: Create layoffs_staging2 with the row_num column
DROP TABLE IF EXISTS layoffs_staging2;

CREATE TABLE layoffs_staging2 LIKE layoffs;

ALTER TABLE layoffs_staging2
ADD COLUMN row_num INT;


-- STEP 4: Load it, stamping row_num on the way in
INSERT INTO layoffs_staging2
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY company,
                        location,
                        total_laid_off,
                        `date`,
                        percentage_laid_off,
                        industry,
                        source,
                        stage,
                        funds_raised,
                        country,
                        date_added
       ) AS row_num
FROM layoffs_staging;

SELECT COUNT(*) FROM layoffs_staging2;


-- STEP 5: Delete duplicates
SET SQL_SAFE_UPDATES = 0;

DELETE FROM layoffs_staging2
WHERE row_num > 1;

-- Verify: should return 0 rows
SELECT *
FROM layoffs_staging2
WHERE row_num > 1;


-- STEP 6: Drop the helper column, it has done its job
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT * FROM layoffs_staging2;
