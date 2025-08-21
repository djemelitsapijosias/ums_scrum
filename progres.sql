-- ENUM types (PostgreSQL way)
CREATE TYPE sex_enum AS ENUM ('M', 'F');
CREATE TYPE role_enum AS ENUM ('admin','accountant','secratory','teacher','student');
CREATE TYPE status_enum AS ENUM ('active','blocked');
CREATE TYPE level_name_enum AS ENUM ('HND1','HND2','HND3','BACHELOR','MASTER1','MASTER2','PHD1','PHD2','PHD3');
CREATE TYPE level_number_enum AS ENUM ('1','2','3','4','5','6','7','8','9','10');
CREATE TYPE installment_status_enum AS ENUM ('pending','paid');
CREATE TYPE grade_enum AS ENUM ('A+','A','B+','B','C+','C','D+','D','F');
CREATE TYPE timetable_status_enum AS ENUM ('archived','current');
CREATE TYPE category_enum AS ENUM ('announcement', 'result', 'event', 'general', 'library');
CREATE TYPE action_type_enum AS ENUM ('EXPORT','IMPORT');

-- Tables
CREATE TABLE section (
  id SERIAL PRIMARY KEY,
  Section_Name VARCHAR(30) NOT NULL
);

CREATE TABLE accounts (
  id SERIAL PRIMARY KEY,
  name VARCHAR(30) NOT NULL,
  number VARCHAR(20) NOT NULL,
  email VARCHAR(255) NOT NULL,
  date_of_birth DATE DEFAULT NULL,
  username VARCHAR(255) NOT NULL,
  password VARCHAR(255) NOT NULL,
  place_of_birth VARCHAR(255) DEFAULT NULL,
  sex sex_enum,
  role role_enum NOT NULL DEFAULT 'student',
  status status_enum NOT NULL DEFAULT 'blocked',
  registration_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE levels (
  id SERIAL PRIMARY KEY,
  level_name level_name_enum NOT NULL,
  degree_in_view VARCHAR(255),
  level_number level_number_enum NOT NULL
);

CREATE TABLE department (
  id SERIAL PRIMARY KEY,
  depart_name VARCHAR(255) NOT NULL,
  section_id INT NOT NULL REFERENCES section(id) ON DELETE CASCADE
);

CREATE TABLE specialty (
  id SERIAL PRIMARY KEY,
  specialty_code VARCHAR(5) NOT NULL,
  specialty_name VARCHAR(80) NOT NULL,
  depart_id INT NOT NULL REFERENCES department(id) ON DELETE CASCADE
);

CREATE TABLE enrollment (
  id SERIAL PRIMARY KEY,
  student_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  level_id INT NOT NULL REFERENCES levels(id) ON DELETE CASCADE,
  specialty_id INT NOT NULL REFERENCES specialty(id) ON DELETE CASCADE,
  Academic_Year VARCHAR(25),
  section_id INT NOT NULL REFERENCES section(id) ON DELETE CASCADE
);

CREATE TABLE course (
  id SERIAL PRIMARY KEY,
  course_name VARCHAR(255),
  credit INT NOT NULL,
  course_number INT NOT NULL
);

CREATE TABLE specialty_course (
  id SERIAL PRIMARY KEY,
  specialty_id INT NOT NULL REFERENCES specialty(id) ON DELETE CASCADE,
  course_id INT NOT NULL REFERENCES course(id) ON DELETE CASCADE
);

CREATE TABLE lecturer_course (
  id SERIAL PRIMARY KEY,
  lecturer_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  course_id INT NOT NULL REFERENCES course(id) ON DELETE CASCADE,
  Hours_assigned INT NOT NULL,
  Payment_assigned INT NOT NULL DEFAULT 0
);

CREATE TABLE first_installment (
  id SERIAL PRIMARY KEY,
  amount_deposited INT NOT NULL DEFAULT 0,
  amount_left INT NOT NULL DEFAULT 0,
  status installment_status_enum DEFAULT 'pending',
  payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE second_installment (
  id SERIAL PRIMARY KEY,
  amount_deposited INT NOT NULL DEFAULT 0,
  amount_left INT NOT NULL DEFAULT 0,
  status installment_status_enum DEFAULT 'pending',
  payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE third_installment (
  id SERIAL PRIMARY KEY,
  amount_deposited INT NOT NULL DEFAULT 0,
  amount_left INT NOT NULL DEFAULT 0,
  status installment_status_enum DEFAULT 'pending',
  payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE student_fees (
  id SERIAL PRIMARY KEY,
  student_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  first_installment_id INT NOT NULL REFERENCES first_installment(id) ON DELETE CASCADE,
  second_installment_id INT NOT NULL REFERENCES second_installment(id) ON DELETE CASCADE,
  third_installment_id INT NOT NULL REFERENCES third_installment(id) ON DELETE CASCADE
);

CREATE TABLE sermester (
  id SERIAL PRIMARY KEY,
  Sermester_name VARCHAR(255)
);

CREATE TABLE grading_system (
  id SERIAL PRIMARY KEY,
  Grade grade_enum,
  MinMark FLOAT NOT NULL DEFAULT 0,
  MaxMark FLOAT NOT NULL DEFAULT 0,
  GP FLOAT NOT NULL DEFAULT 0
);

CREATE TABLE course_semester (
  id SERIAL PRIMARY KEY,
  course_id INT NOT NULL REFERENCES course(id) ON DELETE CASCADE,
  sermester_id INT NOT NULL REFERENCES sermester(id) ON DELETE CASCADE
);

CREATE TABLE student_marks (
  id SERIAL PRIMARY KEY,
  student_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  course_id INT NOT NULL REFERENCES course(id) ON DELETE CASCADE,
  mark INT NOT NULL DEFAULT 0,
  Grade_id INT NOT NULL REFERENCES grading_system(id) ON DELETE CASCADE
);

CREATE TABLE days (
  id SERIAL PRIMARY KEY,
  days_Name VARCHAR(20) NOT NULL
);

CREATE TABLE time_shift (
  id SERIAL PRIMARY KEY,
  session_name VARCHAR(50) NOT NULL,
  time_shift VARCHAR(20) NOT NULL
);

CREATE TABLE time_table (
  id SERIAL PRIMARY KEY,
  level_id INT NOT NULL REFERENCES levels(id) ON DELETE CASCADE,
  specialty_id INT NOT NULL REFERENCES specialty(id) ON DELETE CASCADE,
  day_id INT REFERENCES days(id) ON DELETE CASCADE,
  shift_id INT REFERENCES time_shift(id) ON DELETE CASCADE,
  course_id INT REFERENCES course(id) ON DELETE CASCADE,
  status timetable_status_enum,
  date DATE DEFAULT NULL
);

CREATE TABLE messages (
  id SERIAL PRIMARY KEY,
  sender_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  reciever_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  message_text TEXT NOT NULL,
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  is_read BOOLEAN DEFAULT FALSE,
  read_at TIMESTAMP DEFAULT NULL
);
-- 1. Create a trigger function
CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.read_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 2. Create the trigger on messages table
CREATE TRIGGER set_read_at
BEFORE UPDATE ON messages
FOR EACH ROW
WHEN (OLD.is_read IS DISTINCT FROM NEW.is_read AND NEW.is_read = TRUE)
EXECUTE FUNCTION update_timestamp();

CREATE TABLE activity_logs (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  page VARCHAR(100) NOT NULL,
  action VARCHAR(100) NOT NULL,
  details TEXT DEFAULT NULL,
  ip_address VARCHAR(50) DEFAULT NULL,
  browser_info TEXT DEFAULT NULL,
  logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE category (
  id SERIAL PRIMARY KEY,
  category_name category_enum NOT NULL DEFAULT 'general'
);

CREATE TABLE posts (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  image_path VARCHAR(255),
  file_path VARCHAR(255),
  file_type VARCHAR(50),
  link_url VARCHAR(255),
  category_id INT NOT NULL REFERENCES category(id) ON DELETE CASCADE,
  author INT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE backup_logs (
    id SERIAL PRIMARY KEY,
    action_type action_type_enum NOT NULL,
    file_name VARCHAR(255),
    user_id INT REFERENCES accounts(id) ON DELETE SET NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



-- ==============================  
-- DATA INSERTION (POSTGRESQL VERSION)
-- ==============================  

-- Admin
INSERT INTO accounts (name, number, email, date_of_birth, username, password, place_of_birth, sex, role, status) VALUES
('Admin User', '+237600000001', 'admin@ums.com', '1985-01-01', 'adminuser', 'securepassword', 'Bafoussam', 'M', 'admin', 'active'),
('EMPTY', '+237600000000', 'empty@ums.com', '1985-01-01', 'empty', 'emptyuser', 'empty', 'M', 'teacher', 'active');

-- Students
INSERT INTO accounts (name, number, email, date_of_birth, username, password, place_of_birth, sex, role, status) VALUES
('Josias Djemeli', '+237683642316', 'josiasdjemeli@gmail.com', '2002-06-16', 'josias', 'student123', 'Bafoussam', 'M', 'student', 'active'),
('Alice Minka', '+237650000002', 'alice@ums.com', '2004-01-15', 'alice', 'student456', 'Bafoussam', 'F', 'student', 'active'),
('Brian Kamga', '+237650000003', 'brian@ums.com', '2005-03-20', 'brian', 'student789', 'Bafoussam', 'M', 'student', 'active'),
('Cynthia Ndem', '+237650000004', 'cynthia@ums.com', '2005-05-10', 'cynthia', 'student321', 'Bafoussam', 'M', 'student', 'active'),
('David Fokou', '+237650000005', 'david@ums.com', '2005-07-01', 'david', 'student654', 'Bafoussam', 'M', 'student', 'active'),
('Emeline Talla', '+237650000006', 'emeline@ums.com', '2005-08-18', 'emeline', 'student987', 'Bafoussam', 'F', 'student', 'active'),
('Franck Simo', '+237650000007', 'franck@ums.com', '2005-10-30', 'franck', 'student000', 'Bafoussam', 'M', 'student', 'active'),
('Gloria Tchoua', '+237650000008', 'gloria@ums.com', '2005-11-12', 'gloria', 'student999', 'Bafoussam', 'F', 'student', 'active'),
('Henriette Mouafo', '+237650000009', 'henriette@ums.com', '2005-12-25', 'henriette', 'student888', 'Bafoussam', 'F', 'student', 'active'),
('Ivan Ndongo', '+237650000010', 'ivan@ums.com', '2005-04-04', 'ivan', 'student777', 'Bafoussam', 'M', 'student', 'active');

-- Teachers
INSERT INTO accounts (name, number, email, date_of_birth, username, password, place_of_birth, sex, role, status) VALUES
('John Smith', '+237600000002', 'jsmith@ums.com', '1980-06-10', 'jsmith', 'teach123', 'Bafoussam', 'M', 'teacher', 'active'),
('Jane Doe', '+237600000003', 'jdoe@ums.com', '1985-07-15', 'jdoe', 'teach456', 'Bafoussam', 'F', 'teacher', 'active'),
('Albert Jones', '+237600000004', 'ajones@ums.com', '1979-08-22', 'ajones', 'teach789', 'Bafoussam', 'M', 'teacher', 'active'),
('Clara Evans', '+237600000005', 'cevans@ums.com', '1982-03-30', 'cevans', 'teach000', 'Bafoussam', 'F', 'teacher', 'active'),
('George Lee', '+237600000006', 'glee@ums.com', '1983-12-01', 'glee', 'teach111', 'Bafoussam', 'M', 'teacher', 'active');

-- Section
INSERT INTO section(section_name) VALUES
('Anglophone Section'),
('Frangophone Section');

-- Levels
INSERT INTO levels (level_name, degree_in_view, level_number) VALUES
('HND1', 'HIGHER NATIONAL DIPLOMA', '1'),
('HND2', 'HIGHER NATIONAL DIPLOMA', '2'),
('HND3', 'HIGHER NATIONAL DIPLOMA', '3'),
('BACHELOR', 'BACHELOR DEGREE', '4'),
('MASTER1', 'MASTER', '5'),
('MASTER2', 'MASTER', '6'),
('PHD1', 'DOCTORATE DEGREE', '7'),
('PHD2', 'DOCTORATE DEGREE', '8'),
('PHD3', 'DOCTORATE DEGREE', '9');

-- Days
INSERT INTO days(days_name) VALUES
('Monday'),
('Tuesday'),
('Wednesday'),
('Thursday'),
('Friday'),
('Saturday'),
('Sunday');

-- Time shift
INSERT INTO time_shift(session_name, time_shift) VALUES
('Morning', '8h00-10h00'),
('Morning', '10h00-12h00'),
('Evening', '13h00-15h00'),
('Evening', '15h00-17h00');

-- Post categories
INSERT INTO category(category_name) VALUES
('announcement'),
('result'),
('event'),
('library'),
('general');

-- Department
INSERT INTO department(depart_name, section_id) VALUES
('Computer Engineering', 1);

-- Specialty
INSERT INTO specialty(specialty_code, specialty_name, depart_id) VALUES
('SWE', 'Software Engineering', 1),
('CSN', 'Computer Science And Network', 1),
('DBM', 'Data Base Management', 1);

-- Semester
INSERT INTO sermester(sermester_name) VALUES
('1st'),
('2nd'),
('Empty');

-- Courses
INSERT INTO course(course_name, credit, course_number) VALUES
('--EMPTY--', 0, 0),
('Engineering Maths I', 5, 1),
('Basic Environment I', 4, 2),
('Digital Electronics', 3, 3),
('Introduction To Algorithms', 5, 4),
('Introduction To Software Engineering', 7, 5),
('Multi-media data processing', 3, 6),
('English and general accounting', 3, 7),
('Engineering Maths II', 5, 8),
('Basic Environment II', 5, 9),
('Architecture', 4, 10),
('Database And MERISE', 5, 11),
('Programing I', 5, 12),
('Maintenance and legal regulations', 4, 13),
('Economics and French Language', 3, 14);

-- Lecturer-Course assignment
INSERT INTO lecturer_course (lecturer_id, course_id, hours_assigned) VALUES
(2, 1, 0),
(13, 2, 60),
(12, 3, 60),
(14, 4, 60),
(14, 5, 60),
(15, 6, 60),
(15, 7, 60),
(16, 8, 60),
(16, 9, 60),
(17, 10, 60),
(17, 11, 60),
(13, 12, 60),
(14, 13, 60),
(15, 14, 60),
(16, 15, 60);

-- Course-Semester relation
INSERT INTO course_semester(course_id, sermester_id) VALUES 
(1, 3),
(2, 1),
(3, 1),
(4, 1),
(5, 1),
(6, 1),
(7, 1),
(8, 1),
(9, 2),
(10, 2),
(11, 2),
(12, 2),
(13, 2),
(14, 2),
(15, 2);

-- Grading system
INSERT INTO grading_system(grade, minmark, maxmark, gp) VALUES
('A', 80, 100, 4.0),
('B+', 70, 79, 3.5),
('B', 60, 69, 3.0),
('C+', 55, 59, 2.5),
('C', 50, 55, 2.0),
('D+', 45, 50, 1.5),
('D', 40, 45, 1.0),
('F', 0, 39, 0.0);

-- Enrollment
INSERT INTO enrollment (student_id, level_id, specialty_id, academic_year, section_id) VALUES
(3, 2, 1, '2024/2025', 1),
(4, 2, 1, '2024/2025', 1),
(5, 2, 1, '2024/2025', 1),
(6, 2, 1, '2024/2025', 1),
(7, 2, 1, '2024/2025', 1),
(8, 2, 1, '2024/2025', 1),
(9, 2, 1, '2024/2025', 1),
(10, 2, 1, '2024/2025', 1),
(11, 2, 1, '2024/2025', 1),
(12, 2, 1, '2024/2025', 1);

-- Specialty-Course assignment
INSERT INTO specialty_course (specialty_id, course_id) VALUES
(1, 2),(1, 3),(1, 4),(1, 5),(1, 6),(1, 7),(1, 8),(1, 9),
(1, 10),(1, 11),(1, 12),(1, 13),(1, 14),(1, 15);

-- Student Marks (example for student 3–12)
-- Student 3
INSERT INTO student_marks (student_id, course_id, mark, grade_id) VALUES
(3, 2, 70, 2), (3, 3, 53, 5), (3, 4, 67, 3), (3, 5, 65, 3), (3, 6, 75, 2),
(3, 7, 61, 3), (3, 8, 60, 5), (3, 9, 58, 3), (3, 10, 77, 2), (3, 11, 73, 5),
(3, 12, 64, 3), (3, 13, 80, 1), (3, 14, 65, 3), (3, 15, 61, 3);

-- Student 4
INSERT INTO student_marks (student_id, course_id, mark, grade_id) VALUES
(4, 2, 70, 2), (4, 3, 62, 3), (4, 4, 55, 4), (4, 5, 67, 3), (4, 6, 58, 4),
(4, 7, 52, 5), (4, 8, 77, 2), (4, 9, 72, 2), (4, 10, 60, 3), (4, 11, 69, 3),
(4, 12, 65, 3), (4, 13, 75, 2), (4, 14, 53, 5), (4, 15, 68, 3);

-- ====== Student 5 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(5, 2, 60, 3), (5, 3, 63, 3), (5, 4, 65, 3), (5, 5, 66, 3),
(5, 6, 55, 4), (5, 7, 57, 4), (5, 8, 78, 2), (5, 9, 74, 2), (5,10, 67, 3),
(5,11, 71, 2), (5,12, 70, 2), (5,13, 76, 2), (5,14, 60, 3),(5, 15, 71, 2);

-- ====== Student 6 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(6, 2, 62, 3), (6, 3, 60, 3), (6, 4, 58, 4), (6, 5, 59, 4),
(6, 6, 54, 5), (6, 7, 60, 3), (6, 8, 65, 3), (6, 9, 69, 3), (6,10, 68, 3),
(6,11, 67, 3), (6,12, 70, 2), (6,13, 72, 2), (6,14, 51, 5),(6, 15, 80, 1);

-- ====== Student 7 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(7, 2, 61, 3), (7, 3, 69, 3), (7, 4, 63, 3), (7, 5, 62, 3),
(7, 6, 56, 4), (7, 7, 59, 4), (7, 8, 75, 2), (7, 9, 72, 2), (7,10, 70, 2),
(7,11, 68, 3), (7,12, 66, 3), (7,13, 78, 2), (7,14, 52, 5),(7, 15, 73, 2);

-- ====== Student 8 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(8, 2, 59, 4), (8, 3, 60, 3), (8, 4, 62, 3), (8, 5, 61, 3),
(8, 6, 53, 5), (8, 7, 56, 4), (8, 8, 74, 2), (8, 9, 73, 2), (8,10, 72, 2),
(8,11, 70, 2), (8,12, 65, 3), (8,13, 74, 2), (8,14, 54, 5),(8, 15, 64, 3);

-- ====== Student 9 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(9, 2, 63, 3), (9, 3, 64, 3), (9, 4, 69, 3), (9, 5, 66, 3),
(9, 6, 60, 3), (9, 7, 61, 3), (9, 8, 70, 2), (9, 9, 75, 2), (9,10, 74, 2),
(9,11, 72, 2), (9,12, 70, 2), (9,13, 77, 2), (9,14, 53, 5), (9, 15, 68, 3);

-- ====== Student 10 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(10, 2, 67, 3), (10, 3, 62, 3), (10, 4, 61, 3), (10, 5, 65, 3),
(10, 6, 60, 3), (10, 7, 63, 3), (10, 8, 73, 2), (10, 9, 74, 2), (10,10, 72, 2),
(10,11, 69, 3), (10,12, 66, 3), (10,13, 76, 2), (10,14, 55, 4),(10, 15, 66, 3);

-- ====== Student 11 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(11, 2, 70, 2), (11, 3, 71, 2), (11, 4, 60, 3), (11, 5, 64, 3),
(11, 6, 54, 5), (11, 7, 55, 4), (11, 8, 75, 2), (11, 9, 77, 2), (11,10, 70, 2),
(11,11, 72, 2), (11,12, 68, 3), (11,13, 74, 2), (11,14, 52, 5),(11, 15, 65, 3);

-- ====== Student 12 ======
INSERT INTO student_marks (student_id, course_id, mark, Grade_id) VALUES
(12, 2, 66, 3), (12, 3, 58, 4), (12, 4, 72, 2), (12, 5, 64, 3),
(12, 6, 52, 5), (12, 7, 61, 3), (12, 8, 70, 2), (12, 9, 74, 2), (12,10, 63, 3),
(12,11, 68, 3), (12,12, 66, 3), (12,13, 73, 2), (12,14, 50, 5),(12, 15, 75, 2);

-- First Installments
INSERT INTO first_installment (amount_deposited, amount_left, status) VALUES
(150000, 50000, 'pending'),
(200000, 0, 'paid'),
(180000, 20000, 'pending'),
(200000, 0, 'paid'),
(170000, 30000, 'pending'),
(200000, 0, 'paid'),
(150000, 50000, 'pending'),
(160000, 40000, 'pending'),
(200000, 0, 'paid'),
(180000, 20000, 'pending');

-- Second Installments
INSERT INTO second_installment (amount_deposited, amount_left, status) VALUES
(100000, 50000, 'pending'),
(150000, 0, 'paid'),
(120000, 30000, 'pending'),
(150000, 0, 'paid'),
(130000, 20000, 'pending'),
(150000, 0, 'paid'),
(120000, 30000, 'pending'),
(130000, 20000, 'pending'),
(150000, 0, 'paid'),
(140000, 10000, 'pending');

-- Third Installments
INSERT INTO third_installment (amount_deposited, amount_left, status) VALUES
(50000, 50000, 'pending'),
(100000, 0, 'paid'),
(80000, 20000, 'pending'),
(100000, 0, 'paid'),
(90000, 10000, 'pending'),
(100000, 0, 'paid'),
(70000, 30000, 'pending'),
(90000, 10000, 'pending'),
(100000, 0, 'paid'),
(80000, 20000, 'pending');

-- Student Fees linking
INSERT INTO student_fees (student_id, first_installment_id, second_installment_id, third_installment_id) VALUES
(3,1,1,1),
(4,2,2,2),
(5,3,3,3),
(6,4,4,4),
(7,5,5,5),
(8,6,6,6),
(9,7,7,7),
(10,8,8,8),
(11,9,9,9),
(12,10,10,10);

-- Messages
INSERT INTO messages (sender_id, reciever_id, message_text) VALUES
(2, 1, 'Hello Admin, I have completed my second installment payment.'),
(1, 2, 'Thanks for the update. Your payment status has been verified.'),
(2, 3, 'Good afternoon, I need help with the OOM UML project.'),
(3, 2, 'Sure. Let’s meet after class tomorrow.');