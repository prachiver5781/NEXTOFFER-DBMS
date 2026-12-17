DROP DATABASE IF EXISTS NextOfferDB;
CREATE DATABASE NextOfferDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE NextOfferDB;



CREATE TABLE STUDENT (
    Student_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Date_of_Birth DATE,
    Registration_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    House_No VARCHAR(30),
    Street VARCHAR(100),
    City VARCHAR(80),
    State VARCHAR(80),
    Pincode VARCHAR(12)
) ENGINE=InnoDB;

CREATE TABLE STUDENT_PHONE (
    Student_ID INT NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    PRIMARY KEY (Student_ID, Phone),
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE SKILL (
    Skill_ID INT AUTO_INCREMENT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Skill_Category VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE STUDENT_SKILL (
    Student_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Proficiency_Level ENUM('Beginner', 'Intermediate', 'Advanced') NOT NULL,
    Experience_Years DECIMAL(4,1) NOT NULL DEFAULT 0,
    PRIMARY KEY (Student_ID, Skill_ID),
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID) ON DELETE CASCADE,
    FOREIGN KEY (Skill_ID) REFERENCES SKILL (Skill_ID) ON DELETE CASCADE,
    CHECK (Experience_Years >= 0)
) ENGINE=InnoDB;

CREATE TABLE TOPIC (
    Topic_ID INT AUTO_INCREMENT PRIMARY KEY,
    Topic_Name VARCHAR(120) NOT NULL,
    Topic_Type VARCHAR(80),
    Description TEXT,
    Difficulty_Level ENUM('Easy', 'Medium', 'Hard') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE QUESTION (
    Question_ID INT AUTO_INCREMENT PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    Description TEXT,
    Difficulty ENUM('Easy', 'Medium', 'Hard') NOT NULL,
    Question_Type VARCHAR(60),
    Expected_Output TEXT
) ENGINE=InnoDB;

CREATE TABLE TOPIC_QUESTION (
    Topic_ID INT NOT NULL,
    Question_ID INT NOT NULL,
    Display_Order INT NOT NULL,
    PRIMARY KEY (Topic_ID, Question_ID),
    UNIQUE (Topic_ID, Display_Order),
    FOREIGN KEY (Topic_ID) REFERENCES TOPIC (Topic_ID) ON DELETE CASCADE,
    FOREIGN KEY (Question_ID) REFERENCES QUESTION (Question_ID) ON DELETE CASCADE,
    CHECK (Display_Order > 0)
) ENGINE=InnoDB;

CREATE TABLE SUBMISSION (
    Submission_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Question_ID INT NOT NULL,
    Submitted_Code MEDIUMTEXT NOT NULL,
    Language VARCHAR(40) NOT NULL,
    Submitted_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Status VARCHAR(40) NOT NULL,
    Execution_Time DECIMAL(8,3),
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID),
    FOREIGN KEY (Question_ID) REFERENCES QUESTION (Question_ID),
    CHECK (Execution_Time IS NULL OR Execution_Time >= 0)
) ENGINE=InnoDB;

CREATE TABLE ROADMAP (
    Roadmap_ID INT AUTO_INCREMENT PRIMARY KEY,
    Roadmap_Name VARCHAR(150) NOT NULL,
    Description TEXT,
    Duration_Days INT NOT NULL,
    Difficulty_Level ENUM('Easy', 'Medium', 'Hard'),
    CHECK (Duration_Days > 0)
) ENGINE=InnoDB;

CREATE TABLE ROADMAP_WEEK (
    Week_ID INT AUTO_INCREMENT PRIMARY KEY,
    Roadmap_ID INT NOT NULL,
    Week_Number INT NOT NULL,
    Week_Title VARCHAR(150) NOT NULL,
    Description TEXT,
    Start_Date DATE,
    End_Date DATE,
    UNIQUE (Roadmap_ID, Week_Number),
    FOREIGN KEY (Roadmap_ID) REFERENCES ROADMAP (Roadmap_ID) ON DELETE CASCADE,
    CHECK (Week_Number > 0),
    CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date)
) ENGINE=InnoDB;

CREATE TABLE STUDENT_ROADMAP (
    Student_ID INT NOT NULL,
    Roadmap_ID INT NOT NULL,
    Enrolled_On DATE NOT NULL,
    Assigned_On DATE,
    Completion_Status VARCHAR(40) NOT NULL DEFAULT 'Not Started',
    PRIMARY KEY (Student_ID, Roadmap_ID),
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID) ON DELETE CASCADE,
    FOREIGN KEY (Roadmap_ID) REFERENCES ROADMAP (Roadmap_ID) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE MOCK_INTERVIEW (
    Interview_ID INT AUTO_INCREMENT PRIMARY KEY,
    Interview_Name VARCHAR(150) NOT NULL,
    Interview_Type VARCHAR(80),
    Duration_Minutes INT NOT NULL,
    Total_Questions INT NOT NULL,
    Passing_Percentage DECIMAL(5,2) NOT NULL,
    CHECK (Duration_Minutes > 0 AND Total_Questions > 0),
    CHECK (Passing_Percentage BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE INTERVIEW_QUESTION (
    Interview_Question_ID INT AUTO_INCREMENT PRIMARY KEY,
    Question_Text TEXT NOT NULL,
    Suggested_Answer TEXT,
    Difficulty ENUM('Easy', 'Medium', 'Hard') NOT NULL,
    Question_Type VARCHAR(60)
) ENGINE=InnoDB;

CREATE TABLE MOCK_INTERVIEW_QUESTION (
    Interview_ID INT NOT NULL,
    Interview_Question_ID INT NOT NULL,
    Display_Order INT NOT NULL,
    Marks DECIMAL(6,2) NOT NULL DEFAULT 1,
    PRIMARY KEY (Interview_ID, Interview_Question_ID),
    UNIQUE (Interview_ID, Display_Order),
    FOREIGN KEY (Interview_ID) REFERENCES MOCK_INTERVIEW (Interview_ID) ON DELETE CASCADE,
    FOREIGN KEY (Interview_Question_ID) REFERENCES INTERVIEW_QUESTION (Interview_Question_ID),
    CHECK (Display_Order > 0 AND Marks >= 0)
) ENGINE=InnoDB;

CREATE TABLE INTERVIEW_ATTEMPT (
    Attempt_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Interview_ID INT NOT NULL,
    Attempted_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Score DECIMAL(8,2) NOT NULL,
    Percentage DECIMAL(5,2),
    Outcome VARCHAR(20) NOT NULL,
    Time_Taken INT,
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID),
    FOREIGN KEY (Interview_ID) REFERENCES MOCK_INTERVIEW (Interview_ID),
    CHECK (Score >= 0),
    CHECK (Percentage IS NULL OR Percentage BETWEEN 0 AND 100),
    CHECK (Time_Taken IS NULL OR Time_Taken >= 0)
) ENGINE=InnoDB;

CREATE TABLE PROJECT (
    Project_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Project_Name VARCHAR(150) NOT NULL,
    Description TEXT,
    Start_Date DATE,
    End_Date DATE,
    Project_URL VARCHAR(255),
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID) ON DELETE CASCADE,
    CHECK (End_Date IS NULL OR Start_Date IS NULL OR End_Date >= Start_Date)
) ENGINE=InnoDB;

CREATE TABLE PROGRESS (
    Progress_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL UNIQUE,
    Completion_Percentage DECIMAL(5,2) NOT NULL,
    Current_Streak INT NOT NULL DEFAULT 0,
    Last_Practice_Date DATE,
    Status VARCHAR(40) NOT NULL,
    FOREIGN KEY (Student_ID) REFERENCES STUDENT (Student_ID) ON DELETE CASCADE,
    CHECK (Completion_Percentage BETWEEN 0 AND 100),
    CHECK (Current_Streak >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS SUBMISSION_STATUS_AUDIT (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Submission_ID INT NOT NULL,
    Old_Status VARCHAR(40),
    New_Status VARCHAR(40),
    Changed_At DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Submission_ID) REFERENCES SUBMISSION (Submission_ID)
        ON DELETE CASCADE
) ENGINE=InnoDB;






START TRANSACTION;

INSERT INTO STUDENT
    (Student_ID, First_Name, Last_Name, Email, Date_of_Birth,
     Registration_Date, House_No, Street, City, State, Pincode)
VALUES
    (1, 'Aditi', 'Sharma', 'aditi@example.com', '2006-04-12',
     '2026-08-01 09:00:00', '12B', 'Park Road', 'Patiala', 'Punjab', '147001'),
    (2, 'Kabir', 'Singh', 'kabir@example.com', '2005-11-20',
     '2026-08-02 10:00:00', '48', 'Lake Lane', 'Chandigarh', 'Chandigarh', '160017'),
    (3, 'Meera', 'Rao', 'meera@example.com', NULL,
     '2026-08-03 11:00:00', NULL, NULL, NULL, NULL, NULL);

INSERT INTO STUDENT_PHONE (Student_ID, Phone)
VALUES
    (1, '202-555-0101'),
    (1, '202-555-0102'),
    (2, '202-555-0103');

INSERT INTO SKILL (Skill_ID, Skill_Name, Skill_Category)
VALUES
    (1, 'Python', 'Programming'),
    (2, 'SQL', 'Databases');

INSERT INTO STUDENT_SKILL
    (Student_ID, Skill_ID, Proficiency_Level, Experience_Years)
VALUES
    (1, 1, 'Intermediate', 1.0),
    (1, 2, 'Beginner', 0.5),
    (2, 1, 'Beginner', 0.5);

INSERT INTO TOPIC (Topic_ID, Topic_Name, Topic_Type, Description, Difficulty_Level)
VALUES
    (1, 'Arrays', 'DSA', 'Array traversal practice', 'Easy'),
    (2, 'Python Basics', 'Programming', 'Core Python exercises', 'Easy');

INSERT INTO QUESTION
    (Question_ID, Title, Description, Difficulty, Question_Type, Expected_Output)
VALUES
    (1, 'Sum an array', 'Add the elements of [2,3,4].', 'Easy', 'Coding', '9'),
    (2, 'Maximum element', 'Find the largest item in [2,8,5].', 'Easy', 'Coding', '8');

INSERT INTO TOPIC_QUESTION (Topic_ID, Question_ID, Display_Order)
VALUES
    (1, 1, 1),
    (1, 2, 2),
    (2, 1, 1);

INSERT INTO SUBMISSION
    (Submission_ID, Student_ID, Question_ID, Submitted_Code, Language,
     Submitted_At, Status, Execution_Time)
VALUES
    (1, 1, 1, 'print(2+3+4)', 'Python', '2026-08-06 09:30:00', 'Accepted', 0.015),
    (2, 1, 1, 'print(sum([2,3,4]))', 'Python', '2026-08-06 10:00:00', 'Accepted', 0.012),
    (3, 2, 2, 'print(max([2,8,5]))', 'Python', '2026-08-07 09:30:00', 'Accepted', 0.016);

INSERT INTO ROADMAP
    (Roadmap_ID, Roadmap_Name, Description, Duration_Days, Difficulty_Level)
VALUES
    (1, 'Coding Foundations', 'Practice arrays and basic algorithms.', 14, 'Easy'),
    (2, 'Database Basics', 'Practice relational design.', 7, 'Easy');

INSERT INTO ROADMAP_WEEK
    (Week_ID, Roadmap_ID, Week_Number, Week_Title, Description, Start_Date, End_Date)
VALUES
    (1, 1, 1, 'Arrays', 'Practice traversal.', '2026-08-03', '2026-08-09'),
    (2, 1, 2, 'Sorting', 'Practice comparison sorting.', '2026-08-10', '2026-08-16'),
    (3, 2, 1, 'Keys', 'Practice primary and foreign keys.', '2026-08-03', '2026-08-09');

INSERT INTO STUDENT_ROADMAP
    (Student_ID, Roadmap_ID, Enrolled_On, Assigned_On, Completion_Status)
VALUES
    (1, 1, '2026-08-03', '2026-08-03', 'In Progress'),
    (2, 2, '2026-08-04', NULL, 'Not Started');

INSERT INTO MOCK_INTERVIEW
    (Interview_ID, Interview_Name, Interview_Type, Duration_Minutes,
     Total_Questions, Passing_Percentage)
VALUES
    (1, 'Programming Round', 'Technical', 30, 2, 60.00),
    (2, 'Database Round', 'Technical', 20, 1, 60.00);

INSERT INTO INTERVIEW_QUESTION
    (Interview_Question_ID, Question_Text, Suggested_Answer, Difficulty, Question_Type)
VALUES
    (1, 'What is a primary key?', 'A selected candidate key.', 'Easy', 'Conceptual'),
    (2, 'Why use an index?', 'To speed up suitable lookups.', 'Easy', 'Conceptual');

INSERT INTO MOCK_INTERVIEW_QUESTION
    (Interview_ID, Interview_Question_ID, Display_Order, Marks)
VALUES
    (1, 1, 1, 5.00),
    (1, 2, 2, 5.00),
    (2, 1, 1, 10.00);

INSERT INTO INTERVIEW_ATTEMPT
    (Attempt_ID, Student_ID, Interview_ID, Attempted_At, Score, Percentage,
     Outcome, Time_Taken)
VALUES
    (1, 1, 1, '2026-08-08 10:00:00', 5.00, 50.00, 'Fail', 22),
    (2, 1, 1, '2026-08-09 10:00:00', 8.00, 80.00, 'Pass', 24),
    (3, 2, 2, '2026-08-09 12:00:00', 7.00, 70.00, 'Pass', 15);

INSERT INTO PROJECT
    (Project_ID, Student_ID, Project_Name, Description, Start_Date, End_Date, Project_URL)
VALUES
    (1, 1, 'Practice Tracker', 'Tracks solved exercises.', '2026-08-01', '2026-08-07', 'https://example.com/tracker'),
    (2, 1, 'Array Visualizer', 'Displays array steps.', '2026-08-08', NULL, NULL),
    (3, 2, 'SQL Notebook', 'Collects practice queries.', '2026-08-04', NULL, 'https://example.com/notebook');

INSERT INTO PROGRESS
    (Progress_ID, Student_ID, Completion_Percentage, Current_Streak,
     Last_Practice_Date, Status)
VALUES
    (1, 1, 45.00, 3, '2026-08-09', 'In Progress'),
    (2, 2, 20.00, 1, '2026-08-09', 'In Progress');

COMMIT;

SHOW TABLES;




DELIMITER //
DROP PROCEDURE IF EXISTS sp_cursor_student_submission_report //
CREATE PROCEDURE sp_cursor_student_submission_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_first_name VARCHAR(60);
    DECLARE v_last_name VARCHAR(60);
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_accepted INT DEFAULT 0;

    DECLARE cur_students CURSOR FOR
        SELECT Student_ID, First_Name, Last_Name
        FROM STUDENT
        ORDER BY Student_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_submission_report;
    CREATE TEMPORARY TABLE tmp_submission_report (
        Student_ID INT,
        Student_Name VARCHAR(125),
        Total_Submissions INT,
        Accepted_Submissions INT
    );

    OPEN cur_students;
    student_loop: LOOP
        FETCH cur_students INTO v_student_id, v_first_name, v_last_name;
        IF v_done = 1 THEN
            LEAVE student_loop;
        END IF;

        SELECT COUNT(*),
               COUNT(CASE WHEN Status = 'Accepted' THEN 1 END)
        INTO v_total, v_accepted
        FROM SUBMISSION
        WHERE Student_ID = v_student_id;

        INSERT INTO tmp_submission_report
        VALUES (v_student_id, CONCAT(v_first_name, ' ', v_last_name), v_total, v_accepted);
    END LOOP;
    CLOSE cur_students;

    SELECT * FROM tmp_submission_report ORDER BY Student_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_submission_report;
END //
DELIMITER ;

CALL sp_cursor_student_submission_report();


DELIMITER //
DROP PROCEDURE IF EXISTS sp_cursor_roadmap_enrolment_report //
CREATE PROCEDURE sp_cursor_roadmap_enrolment_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_student_id INT;
    DECLARE v_roadmap_id INT;
    DECLARE v_student_name VARCHAR(125);
    DECLARE v_roadmap_name VARCHAR(150);
    DECLARE v_enrolled DATE;
    DECLARE v_status VARCHAR(40);

    DECLARE cur_enrolments CURSOR FOR
        SELECT sr.Student_ID, sr.Roadmap_ID,
               CONCAT(s.First_Name, ' ', s.Last_Name),
               r.Roadmap_Name, sr.Enrolled_On,
               sr.Completion_Status
        FROM STUDENT_ROADMAP sr
        JOIN STUDENT s ON s.Student_ID = sr.Student_ID
        JOIN ROADMAP r ON r.Roadmap_ID = sr.Roadmap_ID
        ORDER BY sr.Student_ID, sr.Roadmap_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_roadmap_report;
    CREATE TEMPORARY TABLE tmp_roadmap_report (
        Student_ID INT,
        Roadmap_ID INT,
        Student_Name VARCHAR(125),
        Roadmap_Name VARCHAR(150),
        Enrolled_On DATE,
        Completion_Status VARCHAR(40)
    );

    OPEN cur_enrolments;
    enrolment_loop: LOOP
        FETCH cur_enrolments
        INTO v_student_id, v_roadmap_id, v_student_name,
             v_roadmap_name, v_enrolled, v_status;
        IF v_done = 1 THEN
            LEAVE enrolment_loop;
        END IF;

        INSERT INTO tmp_roadmap_report
        VALUES (v_student_id, v_roadmap_id, v_student_name,
                v_roadmap_name, v_enrolled, v_status);
    END LOOP;
    CLOSE cur_enrolments;

    SELECT * FROM tmp_roadmap_report ORDER BY Student_ID, Roadmap_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_roadmap_report;
END //
DELIMITER ;

CALL sp_cursor_roadmap_enrolment_report();


DELIMITER //
DROP PROCEDURE IF EXISTS sp_enrol_student_in_roadmap //
CREATE PROCEDURE sp_enrol_student_in_roadmap(
    IN p_student_id INT,
    IN p_roadmap_id INT,
    IN p_enrolled_on DATE,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_student_count INT DEFAULT 0;
    DECLARE v_roadmap_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR 1062
        SET p_message = 'This student is already enrolled in this roadmap.';
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
        SET p_message = 'Enrolment could not be completed due to database error.';

    SET p_message = 'Enrolment not completed.';

    IF p_student_id IS NULL OR p_roadmap_id IS NULL OR p_enrolled_on IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student ID, roadmap ID and date are required.';
    END IF;

    SELECT COUNT(*) INTO v_student_count
    FROM STUDENT WHERE Student_ID = p_student_id;
    IF v_student_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_roadmap_count
    FROM ROADMAP WHERE Roadmap_ID = p_roadmap_id;
    IF v_roadmap_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Roadmap does not exist.';
    END IF;

    INSERT INTO STUDENT_ROADMAP
        (Student_ID, Roadmap_ID, Enrolled_On, Assigned_On, Completion_Status)
    VALUES
        (p_student_id, p_roadmap_id, p_enrolled_on, NULL, 'Not Started');

    SET p_message = 'Student enrolled in roadmap successfully.';
END //
DELIMITER ;

SET @enrol_msg = '';
CALL sp_enrol_student_in_roadmap(3, 1, CURDATE(), @enrol_msg);
SELECT @enrol_msg AS Enrolment_Result;


DELIMITER //
DROP PROCEDURE IF EXISTS sp_add_coding_submission //
CREATE PROCEDURE sp_add_coding_submission(
    IN p_student_id INT,
    IN p_question_id INT,
    IN p_submitted_code MEDIUMTEXT,
    IN p_language VARCHAR(40),
    IN p_status VARCHAR(40),
    IN p_execution_time DECIMAL(8,3),
    OUT p_submission_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_student_count INT DEFAULT 0;
    DECLARE v_question_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_submission_id = NULL;
        SET p_message = 'Submission could not be saved. Check the input and database records.';
    END;

    SET p_submission_id = NULL;
    SET p_message = 'Submission not saved.';

    IF p_student_id IS NULL OR p_question_id IS NULL
       OR p_submitted_code IS NULL OR TRIM(p_submitted_code) = ''
       OR p_language IS NULL OR TRIM(p_language) = ''
       OR p_status IS NULL OR TRIM(p_status) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Required submission details are missing.';
    END IF;

    IF p_execution_time IS NOT NULL AND p_execution_time < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Execution time cannot be negative.';
    END IF;

    SELECT COUNT(*) INTO v_student_count
    FROM STUDENT WHERE Student_ID = p_student_id;
    IF v_student_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_question_count
    FROM QUESTION WHERE Question_ID = p_question_id;
    IF v_question_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Question does not exist.';
    END IF;

    INSERT INTO SUBMISSION
        (Student_ID, Question_ID, Submitted_Code, Language, Status, Execution_Time)
    VALUES
        (p_student_id, p_question_id, p_submitted_code, p_language, p_status, p_execution_time);

    SET p_submission_id = LAST_INSERT_ID();
    SET p_message = 'Submission saved successfully.';
END //
DELIMITER ;



DELIMITER //
DROP FUNCTION IF EXISTS fn_accepted_submission_count //
CREATE FUNCTION fn_accepted_submission_count(p_student_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_student_count INT DEFAULT 0;
    DECLARE v_accepted_count INT DEFAULT 0;

    IF p_student_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student ID is required.';
    END IF;

    SELECT COUNT(*) INTO v_student_count
    FROM STUDENT WHERE Student_ID = p_student_id;
    IF v_student_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_accepted_count
    FROM SUBMISSION
    WHERE Student_ID = p_student_id AND Status = 'Accepted';

    RETURN v_accepted_count;
END //
DELIMITER ;

SELECT fn_accepted_submission_count(1) AS Student_1_Accepted;

DELIMITER //
DROP FUNCTION IF EXISTS fn_average_interview_percentage //
CREATE FUNCTION fn_average_interview_percentage(p_student_id INT)
RETURNS DECIMAL(5,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_student_count INT DEFAULT 0;
    DECLARE v_average DECIMAL(5,2) DEFAULT 0.00;

    IF p_student_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student ID is required.';
    END IF;

    SELECT COUNT(*) INTO v_student_count
    FROM STUDENT WHERE Student_ID = p_student_id;
    IF v_student_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist.';
    END IF;

    SELECT IFNULL(ROUND(AVG(Percentage), 2), 0.00)
    INTO v_average
    FROM INTERVIEW_ATTEMPT
    WHERE Student_ID = p_student_id;

    RETURN v_average;
END //
DELIMITER ;

SELECT fn_average_interview_percentage(1) AS Student_1_Avg_Interview_Pct;





DELIMITER //
DROP TRIGGER IF EXISTS trg_submission_update_last_practice //
CREATE TRIGGER trg_submission_update_last_practice
AFTER INSERT ON SUBMISSION
FOR EACH ROW
BEGIN
    UPDATE PROGRESS
    SET Last_Practice_Date = CASE
        WHEN Last_Practice_Date IS NULL OR DATE(NEW.Submitted_At) > Last_Practice_Date
            THEN DATE(NEW.Submitted_At)
        ELSE Last_Practice_Date
    END
    WHERE Student_ID = NEW.Student_ID;
END //
DELIMITER ;

SET @new_sub_id = NULL;
SET @sub_msg = '';
CALL sp_add_coding_submission(1, 2, 'class Solution {}', 'Java', 'Accepted', 12.500, @new_sub_id, @sub_msg);
SELECT @new_sub_id AS Submission_ID, @sub_msg AS Submission_Result;
SELECT Student_ID, Last_Practice_Date FROM PROGRESS WHERE Student_ID = 1;

DELIMITER //
DROP TRIGGER IF EXISTS trg_submission_status_audit //
CREATE TRIGGER trg_submission_status_audit
AFTER UPDATE ON SUBMISSION
FOR EACH ROW
BEGIN
    IF NOT (OLD.Status <=> NEW.Status) THEN
        INSERT INTO SUBMISSION_STATUS_AUDIT
            (Submission_ID, Old_Status, New_Status)
        VALUES
            (NEW.Submission_ID, OLD.Status, NEW.Status);
    END IF;
END //
DELIMITER ;

UPDATE SUBMISSION SET Status = 'Wrong Answer' WHERE Submission_ID = 1;
SELECT * FROM SUBMISSION_STATUS_AUDIT WHERE Submission_ID = 1;
