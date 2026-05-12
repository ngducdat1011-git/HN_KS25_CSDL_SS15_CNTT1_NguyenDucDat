CREATE DATABASE quanlyhocsinh;
USE quanlyhocsinh;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
);

CREATE TABLE grade_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id VARCHAR(5),
    old_score DECIMAL(4, 2),
    new_score DECIMAL(4, 2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

INSERT INTO students
VALUES
	('SV01', 'Le Quoc Huy', 4500000),
	('SV02', 'Doan Minh Thu', 3200000),
	('SV03', 'Phan Gia Bao', 0),
	('SV04', 'Truong Khanh Vy', 1750000);

INSERT INTO subjects
VALUES
	('MH01', 'Cong nghe phan mem', 3),
	('MH02', 'Ky nang lam viec nhom', 4),
	('MH03', 'Co so du lieu', 3),
	('MH04', 'Giai tich', 2);

INSERT INTO grades
VALUES
	('SV01', 'MH01', 8.25),
	('SV01', 'MH03', 6.75),
	('SV02', 'MH02', 3.50),
	('SV02', 'MH04', 7.00),
	('SV03', 'MH01', 9.10),
	('SV03', 'MH02', 8.40),
	('SV04', 'MH03', 2.75),
	('SV04', 'MH04', 5.50);
    
DELIMITER //
CREATE TRIGGER tg_check_score
  BEFORE INSERT ON grades
  FOR EACH ROW
BEGIN
  IF NEW.score > 10 THEN
    SET NEW.score = 10;
  ELSEIF NEW.score< 0 THEN
    SET NEW.score = 0;
  END IF;
END//
DELIMITER ;

START TRANSACTION;
INSERT INTO students
VALUES 
	('SV02', 'Ha Bich Ngoc');
UPDATE students
SET total_debt = 5000000
WHERE student_id = 'SV02';

COMMIT;

DELIMITER //
CREATE TRIGGER tg_log_grade_update
  AFTER UPDATE ON grades
  FOR EACH ROW
BEGIN
  IF OLD.score <> NEW.score THEN
    INSERT INTO grade_log (student_id, old_score, new_score, change_date)
    VALUES 
		(OLD.student_id, OLD.score, NEW.score);
  END IF;
END//

DELIMITER ;
