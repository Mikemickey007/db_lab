CREATE DATABASE score_lab CHARACTER SET utf8mb4;
USE score_lab;

CREATE TABLE students (
    sid INT PRIMARY KEY,
    sname VARCHAR(40) NOT NULL,
    email VARCHAR(80) NOT NULL UNIQUE,
    major VARCHAR(40) NOT NULL DEFAULT 'Undeclared',
    birth_date DATE
) ENGINE=InnoDB;

CREATE TABLE teachers (
    tid INT PRIMARY KEY,
    tname VARCHAR(40) NOT NULL,
    department VARCHAR(40) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE courses (
    cid INT PRIMARY KEY,
    cname VARCHAR(60) NOT NULL,
    credit DECIMAL(3,1) NOT NULL DEFAULT 3.0,
    tid INT NOT NULL,
    CONSTRAINT chk_course_credit
        CHECK (credit > 0 AND credit <= 6),
    CONSTRAINT fk_course_teacher
        FOREIGN KEY (tid) REFERENCES teachers(tid)
        ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE scores (
    sid INT NOT NULL,
    cid INT NOT NULL,
    score DECIMAL(5,2),
    PRIMARY KEY (sid, cid),
    CONSTRAINT chk_score
        CHECK (score BETWEEN 0 AND 100),
    CONSTRAINT fk_score_student
        FOREIGN KEY (sid) REFERENCES students(sid)
        ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_score_course
        FOREIGN KEY (cid) REFERENCES courses(cid)
        ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB;

SHOW DATABASES;
SHOW TABLES;
SHOW COLUMNS FROM students;
SHOW INDEX FROM students;
SHOW CREATE TABLE courses;
SHOW CREATE TABLE scores;

USE score_lab;

SET SESSION SQL_SAFE_UPDATES = 0;

-- 1. Insert single records

INSERT INTO teachers (tid, tname, department)
VALUES (1, 'Alice Brown', 'Computing');

INSERT INTO students (sid, sname, email, birth_date)
VALUES (1, 'Lina Ahmed', 'lina@example.com', '2004-02-10');

-- 2. Insert multiple records

INSERT INTO teachers (tid, tname, department) VALUES
(2, 'David Lee', 'Mathematics'),
(3, 'Emma Wilson', 'Computing');

INSERT INTO students (sid, sname, email, major) VALUES
(2, 'Noah Kim', 'noah@example.com', 'Computing'),
(3, 'Sara Ali', 'sara@example.com', 'Computing');

INSERT INTO courses (cid, cname, tid)
VALUES (101, 'Database Systems', 1);

INSERT INTO courses (cid, cname, credit, tid) VALUES
(102, 'Calculus', 4.0, 2),
(103, 'Programming', 3.0, 3);

INSERT INTO scores (sid, cid, score) VALUES
(1, 101, 78.00),
(2, 101, 84.00),
(3, 101, NULL),
(1, 102, 68.00),
(2, 102, 91.00),
(3, 103, 75.00);

-- 3. Update one record

UPDATE students
SET major = 'Computing'
WHERE sid = 1;

UPDATE scores
SET score = 80.00
WHERE sid = 1 AND cid = 101;

-- 4. Update multiple records

UPDATE courses
SET credit = 3.5
WHERE tid IN (1, 3);

UPDATE scores
SET score = score + 2
WHERE cid = 101;

-- 5. Delete one record

DELETE FROM scores
WHERE sid = 1 AND cid = 102;

-- 6. Delete multiple records

DELETE FROM scores
WHERE cid IN (102, 103);

-- Check results

SELECT * FROM students;
SELECT * FROM teachers;
SELECT * FROM courses;
SELECT * FROM scores;

USE score_lab;

-- 1. Retrieve all columns

SELECT *
FROM students;

-- 2. Choose columns and aliases

SELECT sid AS student_id,
       sname AS student_name,
       major
FROM students;

-- 3. Filter by student name

SELECT sid, sname, major
FROM students
WHERE sname = 'Lina Ahmed';

-- Filter scores greater than or equal to 80

SELECT sid, cid, score
FROM scores
WHERE score >= 80;

-- 4. Combine AND

SELECT sid, cid, score
FROM scores
WHERE cid = 101 AND score >= 85;

-- Combine AND and OR

SELECT sid, cid, score
FROM scores
WHERE cid = 101 AND (score < 85 OR sid = 2);

-- 5. BETWEEN

SELECT sid, cid, score
FROM scores
WHERE cid = 101 AND score BETWEEN 82 AND 86;

-- IN

SELECT sid, cid, score
FROM scores
WHERE cid IN (101, 102)
AND sid IN (1, 3);

-- 6. LIKE

SELECT sid, sname
FROM students
WHERE sname LIKE 'L%';

SELECT sid, sname
FROM students
WHERE sname LIKE '_a%';

-- 7. NULL

SELECT sid, cid, score
FROM scores
WHERE score IS NULL;

SELECT sid, cid, score
FROM scores
WHERE cid = 101 AND score IS NOT NULL;

-- 8. DISTINCT

SELECT DISTINCT department
FROM teachers;

-- 9. ORDER BY

SELECT cid, cname, credit
FROM courses
ORDER BY credit DESC, cid ASC;

USE score_lab;

-- 1. Insert additional scores

INSERT INTO scores (sid, cid, score)
VALUES
(1, 103, 70.00),
(2, 103, 90.00);

-- 2. Display scores

SELECT sid, cid, score
FROM scores
ORDER BY cid ASC, sid ASC;

-- 3. COUNT

SELECT COUNT(*) AS row_count,
       COUNT(score) AS recorded_count
FROM scores;

-- 4. SUM, AVG, MIN, MAX

SELECT SUM(score) AS total_score,
       AVG(score) AS avg_score,
       MIN(score) AS min_score,
       MAX(score) AS max_score
FROM scores;

-- 5. WHERE with aggregate functions

SELECT COUNT(*) AS score_count,
       AVG(score) AS avg_score
FROM scores
WHERE score >= 80;

-- 6. GROUP BY

SELECT cid,
       COUNT(*) AS row_count,
       COUNT(score) AS recorded_count,
       AVG(score) AS avg_score
FROM scores
GROUP BY cid
ORDER BY cid ASC;

-- 7. HAVING

SELECT cid, AVG(score) AS avg_score
FROM scores
GROUP BY cid
HAVING AVG(score) >= 82
ORDER BY avg_score DESC, cid ASC;

-- 8. WHERE + GROUP BY + HAVING

SELECT cid,
       COUNT(*) AS score_count,
       AVG(score) AS avg_score
FROM scores
WHERE score >= 80
GROUP BY cid
HAVING COUNT(*) >= 2
ORDER BY avg_score DESC, cid ASC;

-- 9. INNER JOIN teachers and courses

SELECT c.cid, c.cname, t.tname, t.department
FROM courses AS c
INNER JOIN teachers AS t
ON c.tid = t.tid
ORDER BY c.cid ASC;

-- 10. INNER JOIN students and scores

SELECT sc.cid, s.sid, s.sname, sc.score
FROM scores AS sc
INNER JOIN students AS s
ON sc.sid = s.sid
ORDER BY sc.cid ASC, s.sid ASC;

-- 11. LEFT JOIN

SELECT c.cid, c.cname, sc.sid, sc.score
FROM courses AS c
LEFT JOIN scores AS sc
ON c.cid = sc.cid
ORDER BY c.cid ASC, sc.sid ASC;

-- 12. Find courses without scores

SELECT c.cid, c.cname
FROM courses AS c
LEFT JOIN scores AS sc
ON c.cid = sc.cid
WHERE sc.sid IS NULL
ORDER BY c.cid ASC;

-- 13. COUNT after LEFT JOIN

SELECT c.cid, c.cname,
       COUNT(sc.sid) AS score_rows,
       COUNT(sc.score) AS recorded_count,
       AVG(sc.score) AS avg_score
FROM courses AS c
LEFT JOIN scores AS sc
ON c.cid = sc.cid
GROUP BY c.cid, c.cname
ORDER BY c.cid ASC;

-- 14. Join three tables

SELECT s.sid, s.sname,
       c.cid, c.cname, sc.score
FROM scores AS sc
INNER JOIN students AS s
ON sc.sid = s.sid
INNER JOIN courses AS c
ON sc.cid = c.cid
ORDER BY s.sid ASC, c.cid ASC;

USE score_lab;

-- 1. Inspect course 101

SELECT sid
FROM scores
WHERE cid = 101
ORDER BY sid ASC;

-- 2. Inspect course 103

SELECT sid
FROM scores
WHERE cid = 103
ORDER BY sid ASC;

-- 3. UNION

SELECT sid
FROM scores
WHERE cid = 101
UNION
SELECT sid
FROM scores
WHERE cid = 103
ORDER BY sid ASC;

-- 4. UNION with conditions

SELECT sid
FROM scores
WHERE cid = 101 AND score >= 80
UNION
SELECT sid
FROM scores
WHERE cid = 103 AND score >= 80
ORDER BY sid ASC;

-- 5. UNION ALL

SELECT sid
FROM scores
WHERE cid = 101
UNION ALL
SELECT sid
FROM scores
WHERE cid = 103
ORDER BY sid ASC;

-- 6. UNION ALL with conditions

SELECT sid
FROM scores
WHERE cid = 101 AND score >= 80
UNION ALL
SELECT sid
FROM scores
WHERE cid = 103 AND score >= 80
ORDER BY sid ASC;

-- 7. UNION with multiple columns

SELECT sid, score
FROM scores
WHERE cid = 101
UNION
SELECT sid, score
FROM scores
WHERE cid = 103
ORDER BY sid ASC, score ASC;

-- 8. NOT

SELECT tid, tname, department
FROM teachers
WHERE NOT (department = 'Computing')
ORDER BY tid ASC;

-- 9. NOT with multiple conditions

SELECT cid, cname, credit, tid
FROM courses
WHERE NOT (credit >= 3.5 AND tid = 1)
ORDER BY cid ASC;

-- 10. NOT and NULL

SELECT sid, cid, score
FROM scores
WHERE NOT (score >= 80)
ORDER BY cid ASC, sid ASC;

-- 11. Include NULL explicitly

SELECT sid, cid, score
FROM scores
WHERE NOT (score >= 80) OR score IS NULL
ORDER BY cid ASC, sid ASC;

-- 12. NOT with UNION

SELECT sid
FROM scores
WHERE cid = 101 AND NOT (score < 80)
UNION
SELECT sid
FROM scores
WHERE cid = 103 AND NOT (score < 80)
ORDER BY sid ASC;

USE score_lab;

-- 1. Add scores for course 102

INSERT INTO scores (sid, cid, score)
VALUES
(2, 102, 90.00),
(3, 102, 85.00);

-- 2. Display all scores

SELECT *
FROM scores
ORDER BY cid ASC, sid ASC;

-- 3. Students in course 102

SELECT sid
FROM scores
WHERE cid = 102
ORDER BY sid ASC;

-- 4. Students in course 103

SELECT sid
FROM scores
WHERE cid = 103
ORDER BY sid ASC;

-- 5. INTERSECT

SELECT sid
FROM scores
WHERE cid = 102
INTERSECT
SELECT sid
FROM scores
WHERE cid = 103
ORDER BY sid ASC;

-- 6. EXCEPT

SELECT sid
FROM scores
WHERE cid = 102
EXCEPT
SELECT sid
FROM scores
WHERE cid = 103
ORDER BY sid ASC;

-- 7. Reverse EXCEPT

SELECT sid
FROM scores
WHERE cid = 103
EXCEPT
SELECT sid
FROM scores
WHERE cid = 102
ORDER BY sid ASC;

-- 8. INTERSECT with multiple columns

SELECT sid, score
FROM scores
WHERE cid = 102
INTERSECT
SELECT sid, score
FROM scores
WHERE cid = 103
ORDER BY sid ASC, score ASC;

-- 9. INTERSECT with JOIN and GROUP BY

SELECT s.sid, s.sname
FROM students AS s
INNER JOIN scores AS sc
ON s.sid = sc.sid
GROUP BY s.sid, s.sname
HAVING COUNT(sc.score) >= 2

INTERSECT

SELECT s.sid, s.sname
FROM students AS s
INNER JOIN scores AS sc
ON s.sid = sc.sid
WHERE sc.cid = 102 AND sc.score >= 80
ORDER BY sid ASC;

-- 10. EXCEPT with UNION

SELECT sid
FROM scores
WHERE cid = 101

EXCEPT (
    SELECT sid
    FROM scores
    WHERE cid = 103

    UNION

    SELECT sid
    FROM scores
    WHERE cid = 102 AND score >= 90
)
ORDER BY sid ASC;

USE score_lab;

-- 1. Inspect student IDs

SELECT sid
FROM scores
WHERE cid = 102
ORDER BY sid ASC;

-- 2. IN

SELECT sid, sname
FROM students
WHERE sid IN (
    SELECT sid
    FROM scores
    WHERE cid = 102
)
ORDER BY sid ASC;

-- 3. NOT IN

SELECT sid, sname
FROM students
WHERE sid NOT IN (
    SELECT sid
    FROM scores
    WHERE cid = 102
)
ORDER BY sid ASC;

-- 4. Check repeated IDs

SELECT sid
FROM scores
WHERE score >= 85
ORDER BY sid ASC, cid ASC;

-- 5. IN with repeated IDs

SELECT sid, sname
FROM students
WHERE sid IN (
    SELECT sid
    FROM scores
    WHERE score >= 85
)
ORDER BY sid ASC;

-- 6. IN and NOT IN

SELECT sid, sname
FROM students
WHERE sid IN (
    SELECT sid
    FROM scores
    WHERE cid = 102
)
AND sid NOT IN (
    SELECT sid
    FROM scores
    WHERE cid = 103
)
ORDER BY sid ASC;

-- 7. GROUP BY and HAVING

SELECT sid
FROM scores
GROUP BY sid
HAVING COUNT(score) >= 2
ORDER BY sid ASC;

-- 8. Grouped subquery with JOIN

SELECT s.sid, s.sname, sc.score
FROM students AS s
INNER JOIN scores AS sc
ON s.sid = sc.sid
WHERE sc.cid = 102
AND s.sid IN (
    SELECT sid
    FROM scores
    GROUP BY sid
    HAVING COUNT(score) >= 2
)
ORDER BY s.sid ASC;

-- 9. Insert a practice score

INSERT INTO scores (sid, cid, score)
VALUES (1, 102, 84.00);

-- 10. Check the new course list

SELECT sid, sname
FROM students
WHERE sid IN (
    SELECT sid
    FROM scores
    WHERE cid = 102
)
ORDER BY sid ASC;

-- 11. Update the practice score

UPDATE scores
SET score = 88.00
WHERE sid = 1 AND cid = 102 AND score = 84.00;

-- 12. Find scores of at least 85

SELECT sid, sname
FROM students
WHERE sid IN (
    SELECT sid
    FROM scores
    WHERE cid = 102 AND score >= 85
)
ORDER BY sid ASC;

-- 13. Delete the practice score

DELETE FROM scores
WHERE sid = 1 AND cid = 102 AND score = 88.00;

-- 14. Check NOT IN again

SELECT sid, sname
FROM students
WHERE sid NOT IN (
    SELECT sid
    FROM scores
    WHERE cid = 102
)
ORDER BY sid ASC;

USE score_lab;

-- 1. Inspect course 101 scores

SELECT score
FROM scores
WHERE cid = 101 AND score IS NOT NULL
ORDER BY score ASC;

-- 2. Display course 102 scores

SELECT sid, score
FROM scores
WHERE cid = 102
ORDER BY sid ASC;

-- 3. Greater than SOME

SELECT sid, score
FROM scores
WHERE cid = 102
AND score > SOME (
    SELECT score
    FROM scores
    WHERE cid = 101 AND score IS NOT NULL
)
ORDER BY sid ASC;

-- 4. Greater than ALL

SELECT sid, score
FROM scores
WHERE cid = 102
AND score > ALL (
    SELECT score
    FROM scores
    WHERE cid = 101 AND score IS NOT NULL
)
ORDER BY sid ASC;

-- 5. Less than SOME

SELECT sid, score
FROM scores
WHERE cid = 102
AND score < SOME (
    SELECT score
    FROM scores
    WHERE cid = 101 AND score IS NOT NULL
)
ORDER BY sid ASC;

-- 6. Less than ALL

SELECT sid, score
FROM scores
WHERE cid = 102
AND score < ALL (
    SELECT score
    FROM scores
    WHERE cid = 101 AND score IS NOT NULL
)
ORDER BY sid ASC;

-- 7. Compare with course 103

SELECT sid, score
FROM scores
WHERE cid = 103
AND score > SOME (
    SELECT score
    FROM scores
    WHERE cid = 101 AND score IS NOT NULL
)
ORDER BY sid ASC;

-- 8. Combine with JOIN

SELECT s.sid, s.sname, sc.score
FROM students AS s
INNER JOIN scores AS sc
ON s.sid = sc.sid
WHERE sc.cid = 102
AND sc.score > SOME (
    SELECT score
    FROM scores
    WHERE cid = 101 AND score IS NOT NULL
)
ORDER BY s.sid ASC;

USE score_lab;

-- 1. Derived table without alias (deliberate error)

SELECT a.sid, a.avg_score
FROM (
    SELECT sid, AVG(score) AS avg_score
    FROM scores
    GROUP BY sid
)
WHERE a.avg_score >= 85
ORDER BY a.sid ASC;

-- 2. Correct derived table with alias

SELECT a.sid, a.avg_score
FROM (
    SELECT sid, AVG(score) AS avg_score
    FROM scores
    GROUP BY sid
) AS a
WHERE a.avg_score >= 85
ORDER BY a.sid ASC;

-- 3. Incorrect nested aggregate (deliberate error)

SELECT MAX(AVG(score)) AS highest_avg
FROM scores
GROUP BY sid;

-- 4. Correct two-level aggregation

SELECT MAX(a.avg_score) AS highest_avg
FROM (
    SELECT sid, AVG(score) AS avg_score
    FROM scores
    GROUP BY sid
) AS a;

-- 5. CTE

WITH e9_student_avg AS (
    SELECT sid, AVG(score) AS avg_score
    FROM scores
    GROUP BY sid
)
SELECT sid, avg_score
FROM e9_student_avg
WHERE avg_score >= 85
ORDER BY sid ASC;

-- 6. CTE with multiple query levels

WITH e9_student_avg AS (
    SELECT sid, AVG(score) AS avg_score
    FROM scores
    GROUP BY sid
),
top_avg AS (
    SELECT MAX(avg_score) AS highest_avg
    FROM e9_student_avg
)
SELECT s.sid, s.sname, a.avg_score
FROM e9_student_avg AS a
INNER JOIN top_avg AS t
ON a.avg_score = t.highest_avg
INNER JOIN students AS s
ON a.sid = s.sid
ORDER BY s.sid ASC;

-- 7. Direct UPDATE subquery (deliberate error)

UPDATE scores
SET score = (
    SELECT AVG(score)
    FROM scores
    WHERE cid = 101
)
WHERE sid = 1 AND cid = 101;

-- 8. Correct UPDATE using CTE

WITH course_avg AS (
    SELECT cid, AVG(score) AS avg_score
    FROM scores
    GROUP BY cid
)
UPDATE scores AS sc
INNER JOIN course_avg AS a
ON sc.cid = a.cid
SET sc.score = a.avg_score
WHERE sc.sid = 1 AND sc.cid = 101;

-- 9. Check updated score

SELECT sid, cid, score
FROM scores
WHERE sid = 1 AND cid = 101;

-- 10. Restore original score

UPDATE scores
SET score = 82.00
WHERE sid = 1 AND cid = 101;

-- 11. Incorrect WITH placement (deliberate error)

WITH candidate AS (
    SELECT sid
    FROM students
    WHERE sid = 1
)
INSERT INTO scores (sid, cid, score)
SELECT sid, 102, 84.00
FROM candidate;

-- 12. Correct INSERT with CTE

INSERT INTO scores (sid, cid, score)
WITH candidate AS (
    SELECT sid
    FROM students
    WHERE sid = 1
)
SELECT sid, 102, 84.00
FROM candidate;

-- 13. Check inserted record

SELECT sid, cid, score
FROM scores
WHERE sid = 1 AND cid = 102;

-- 14. Invalid foreign-key INSERT (deliberate error)

INSERT INTO scores (sid, cid, score)
WITH candidate AS (
    SELECT 999 AS sid, 102 AS cid, 84.00 AS score
)
SELECT sid, cid, score
FROM candidate;

-- 15. Remove practice record

DELETE FROM scores
WHERE sid = 1 AND cid = 102 AND score = 84.00;

-- 16. Check final scores

SELECT sid, cid, score
FROM scores
ORDER BY cid ASC, sid ASC;

USE score_lab;

-- 1. Create student average view

CREATE VIEW v_e10_student_avg AS
SELECT sid, AVG(score) AS avg_score
FROM scores
GROUP BY sid;

-- 2. Query student average view

SELECT s.sid, s.sname, a.avg_score
FROM v_e10_student_avg AS a
INNER JOIN students AS s
ON a.sid = s.sid
WHERE a.avg_score >= 85
ORDER BY a.avg_score DESC, s.sid ASC;

-- 3. Inspect view

SHOW CREATE VIEW v_e10_student_avg;

-- 4. Create course statistics view

CREATE VIEW v_e10_course_stats AS
SELECT c.cid, c.cname,
       COUNT(sc.sid) AS enrollment_count,
       COUNT(sc.score) AS recorded_count,
       AVG(sc.score) AS avg_score
FROM courses AS c
LEFT JOIN scores AS sc
ON c.cid = sc.cid
GROUP BY c.cid, c.cname;

-- 5. Query course statistics

SELECT a.cid, a.cname, t.tname,
       a.enrollment_count,
       a.recorded_count,
       a.avg_score
FROM v_e10_course_stats AS a
INNER JOIN courses AS c
ON a.cid = c.cid
INNER JOIN teachers AS t
ON c.tid = t.tid
WHERE a.recorded_count >= 2
AND a.avg_score >= 84
ORDER BY a.avg_score DESC, a.cid ASC;

-- 6. Attempt to update aggregate view (deliberate error)

UPDATE v_e10_student_avg
SET avg_score = 90
WHERE sid = 1;

-- 7. Create simple view

CREATE VIEW v_e10_high_scores AS
SELECT sid, cid, score
FROM scores
WHERE cid = 101 AND score >= 80;

-- 8. Display view

SELECT sid, cid, score
FROM v_e10_high_scores
ORDER BY sid ASC;

-- 9. Update through view

UPDATE v_e10_high_scores
SET score = 75
WHERE sid = 1 AND cid = 101;

-- 10. Check base table

SELECT sid, cid, score
FROM scores
WHERE sid = 1 AND cid = 101;

-- 11. Check view

SELECT sid, cid, score
FROM v_e10_high_scores
ORDER BY sid ASC;

-- 12. Restore score

UPDATE scores
SET score = 82
WHERE sid = 1 AND cid = 101;

-- 13. Add WITH CHECK OPTION

ALTER VIEW v_e10_high_scores AS
SELECT sid, cid, score
FROM scores
WHERE cid = 101 AND score >= 80
WITH CHECK OPTION;

-- 14. Attempt rejected update (deliberate error)

UPDATE v_e10_high_scores
SET score = 75
WHERE sid = 1 AND cid = 101;

-- 15. Check base table

SELECT sid, cid, score
FROM scores
WHERE sid = 1 AND cid = 101;

-- 16. Inspect foreign keys

SHOW CREATE TABLE scores;

-- 17. Replace course foreign key with CASCADE

ALTER TABLE scores
DROP FOREIGN KEY fk_score_course;

ALTER TABLE scores
ADD CONSTRAINT fk_score_course
FOREIGN KEY (cid)
REFERENCES courses(cid)
ON DELETE RESTRICT
ON UPDATE CASCADE;

-- 18. Change course ID

UPDATE courses
SET cid = 202
WHERE cid = 102;

-- 19. Check cascaded records

SELECT c.cid, c.cname, sc.sid, sc.score
FROM courses AS c
INNER JOIN scores AS sc
ON c.cid = sc.cid
WHERE c.cid = 202
ORDER BY sc.sid ASC;

-- 20. Restore course ID

UPDATE courses
SET cid = 102
WHERE cid = 202;

-- 21. Restore RESTRICT

ALTER TABLE scores
DROP FOREIGN KEY fk_score_course;

ALTER TABLE scores
ADD CONSTRAINT fk_score_course
FOREIGN KEY (cid)
REFERENCES courses(cid)
ON DELETE RESTRICT
ON UPDATE RESTRICT;

-- 22. Inspect final structure

SHOW CREATE TABLE scores;

-- 23. Remove practice views

DROP VIEW v_e10_high_scores,
          v_e10_course_stats,
          v_e10_student_avg;
          
USE score_lab;

-- 1. Inspect students

SHOW CREATE TABLE students;

-- 2. Duplicate primary key (deliberate error)

INSERT INTO students (sid, sname, email)
VALUES (1, 'Practice Student', 'e11_new@example.com');

-- 3. Duplicate email (deliberate error)

UPDATE students
SET email = 'lina@example.com'
WHERE sid = 2;

-- 4. NOT NULL violation (deliberate error)

UPDATE students
SET sname = NULL
WHERE sid = 1;

-- 5. Inspect scores

SHOW CREATE TABLE scores;

-- 6. CHECK violation (deliberate error)

UPDATE scores
SET score = 120
WHERE sid = 1 AND cid = 101;

-- 7. Insert NULL score

INSERT INTO scores (sid, cid, score)
VALUES (1, 102, NULL);

-- 8. Check NULL score

SELECT sid, cid, score
FROM scores
WHERE sid = 1 AND cid = 102;

-- 9. Delete practice row

DELETE FROM scores
WHERE sid = 1 AND cid = 102
AND score IS NULL;

-- 10. Add named CHECK constraint

ALTER TABLE students
ADD CONSTRAINT chk_e11_major
CHECK (major IN ('Computing', 'Undeclared'));

-- 11. Invalid major (deliberate error)

UPDATE students
SET major = 'History'
WHERE sid = 1;

-- 12. Valid major

UPDATE students
SET major = 'Undeclared'
WHERE sid = 1;

-- 13. Check major

SELECT sid, major
FROM students
WHERE sid = 1;

-- 14. Restore major

UPDATE students
SET major = 'Computing'
WHERE sid = 1;

-- 15. Remove CHECK constraint

ALTER TABLE students
DROP CHECK chk_e11_major;

-- 16. Invalid foreign key (deliberate error)

INSERT INTO scores (sid, cid, score)
VALUES (999, 102, 84.00);

-- 17. Restricted parent deletion (deliberate error)

DELETE FROM courses
WHERE cid = 102;

-- 18. Grant permissions

GRANT SELECT, UPDATE
ON score_lab.scores
TO 'e11_student'@'localhost';

-- 19. Inspect permissions

SHOW GRANTS FOR 'e11_student'@'localhost';

-- 20. Revoke UPDATE

REVOKE UPDATE
ON score_lab.scores
FROM 'e11_student'@'localhost';

-- 21. Check permissions

SHOW GRANTS FOR 'e11_student'@'localhost';

-- 22. Revoke SELECT

REVOKE SELECT
ON score_lab.scores
FROM 'e11_student'@'localhost';

-- 23. Final permission check

SHOW GRANTS FOR 'e11_student'@'localhost';

USE score_lab;

SET @sid = 1;

SET @name = NULL;
SET @major = NULL;

SELECT sname, major
INTO @name, @major
FROM students
WHERE sid = @sid;

SELECT @sid AS sid,
       @name AS student_name,
       @major AS major;

SET @sid = 999;

SELECT sname, major
INTO @name, @major
FROM students
WHERE sid = @sid;

SHOW WARNINGS;

SELECT @sid AS requested_id,
       @name AS old_name,
       @major AS old_major;
       
DELIMITER //

CREATE PROCEDURE e12_lookup(IN p_sid INT)
BEGIN
    DECLARE v_name VARCHAR(40);
    DECLARE v_major VARCHAR(40);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER
    FOR NOT FOUND SET v_found = FALSE;

    SELECT sname, major
    INTO v_name, v_major
    FROM students
    WHERE sid = p_sid;

    IF v_found THEN
        SELECT p_sid AS sid,
               v_name AS student_name,
               v_major AS major;
    ELSE
        SELECT p_sid AS sid,
               'Student not found' AS message;
    END IF;
END //

DELIMITER ;

-- Test existing student

CALL e12_lookup(1);

-- Test missing student

CALL e12_lookup(999);

DELIMITER //

CREATE PROCEDURE e12_course(IN p_cid INT)
BEGIN
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE grade DECIMAL(5,2);

    DECLARE n INT DEFAULT 0;
    DECLARE graded INT DEFAULT 0;
    DECLARE points DECIMAL(12,2) DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT score
        FROM scores
        WHERE cid = p_cid
        ORDER BY sid;

    DECLARE CONTINUE HANDLER
    FOR NOT FOUND SET done = TRUE;

    OPEN cur;

    read_scores: LOOP

        FETCH cur INTO grade;

        IF done THEN
            LEAVE read_scores;
        END IF;

        SET n = n + 1;

        IF grade IS NOT NULL THEN
            SET graded = graded + 1;
            SET points = points + grade;
        END IF;

    END LOOP;

    CLOSE cur;

    SELECT p_cid AS cid,
           n AS fetched_rows,
           graded AS graded_rows,
           points AS total_points;
END //

DELIMITER ;

-- Test course 101

CALL e12_course(101);

-- Test course without records

CALL e12_course(999);

DELIMITER //

CREATE PROCEDURE e12_practice(IN p_grade DECIMAL(5,2))
BEGIN
    DECLARE added, changed, removed INT;
    DECLARE first_grade, last_grade DECIMAL(5,2);

    INSERT INTO scores (sid, cid, score)
    VALUES (1, 102, p_grade);

    SET added = ROW_COUNT();

    SELECT score
    INTO first_grade
    FROM scores
    WHERE sid = 1 AND cid = 102;

    UPDATE scores
    SET score = 88.00
    WHERE sid = 1 AND cid = 102;

    SET changed = ROW_COUNT();

    SELECT score
    INTO last_grade
    FROM scores
    WHERE sid = 1 AND cid = 102;

    DELETE FROM scores
    WHERE sid = 1 AND cid = 102;

    SET removed = ROW_COUNT();

    SELECT added, first_grade,
           changed, last_grade, removed;
END //

DELIMITER ;

-- Check that the practice key is unused

SELECT COUNT(*) AS practice_rows
FROM scores
WHERE sid = 1 AND cid = 102;

-- Run the procedure

START TRANSACTION;

CALL e12_practice(84.00);

ROLLBACK;

-- Verify that the practice record is absent

SELECT COUNT(*) AS practice_rows
FROM scores
WHERE sid = 1 AND cid = 102;