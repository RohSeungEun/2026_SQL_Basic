-- 26/12/06 View SQL 문법 복습

-- View 간략 설명 -> 빈번한 쿼리, 보안 중시일 시 주목적임.
-- 1) 하나 이상의 테이블이나 다른 뷰 데이터들을 보게 하는 DB임.
-- 2) 테이블 뿐만 아니라 다른 뷰 참조해 새로운 뷰 만들어 사용함.
-- 3) 데이터 조회하는 SELECT문으로 구성됨.
-- 4) 보안성 강화=> 컬럼/데이터만 공개됨=> 소유자 제외 테이블의 원천 정보 알 수 없음.

USE company_db;

-- 부서 테이블과 사원 테이블 참조
SELECT emp.employee_id, emp.employee_name, 
       emp.department_id, dept.department_id
  FROM employees emp, departments dept
  WHERE emp.employee_id = dept.department_id;

-- 위와 같은 결과인 뷰 객체 생성 
CREATE OR REPLACE VIEW emp_dept_v1 AS
SELECT emp.employee_id, emp.employee_name, 
       emp.department_id, dept.department_id
  FROM employees emp, departments dept
  WHERE emp.employee_id = dept.department_id;

-- 생성한 뷰 객체 조회
SELECT * FROM emp_dept_v1;

-- 생성한 뷰 객체 삭제(테이블 원본 데이터 삭제되지 않음)
DROP VIEW emp_dept_v1;




------------------
--21BIT View 배운 내용 정리본 정리
-- VIEW
-- System 계정으로 수행함.
-- create view 권한 필요함.
GRANT create view TO C##BITUSER;

-- C##BITUSER 전환
-- HR.employees 테이블로부터 department_id=10 사원의 View 생성
CREATE TABLE emp_123 
    AS SELECT * FROM HR.employees
        WHERE department_id IN (10, 20, 30);
        
-- Simple View 생성
CREATE OR REPLACE VIEW emp_20
    AS SELECT employee_id, first_name, last_name, salary
        FROM emp_123
        WHERE department_id = 20;
        
DESC emp_20;

-- 마치 일반 테이블처럼 SELECT 조회할 수 있음.
SELECT employee_id, first_name, salary FROM emp_20;

-- SIMPLE VIEW는 제약 사항에 위배되지 않으면 내용 갱신 가능함.
UPDATE emp_20 SET salary = salary * 2;
SELECT first_name, salary FROM emp_123 WHERE department_id = 20;

-- 가급적 VIEW는 조회 전용으로 사용하기를 권장함.
-- WITH READ ONLY 옵션
CREATE OR REPLACE VIEW emp_10
    AS SELECT employee_id, first_name, last_name, salary
    FROM emp_123
    WHERE department_id = 10
    WITH READ ONLY;
    
SELECT * FROM emp_10;
UPDATE emp_10 SET salary = salary * 2;

DESC book;

INSERT INTO book (book_id, title, author_id)
VALUES(1, '토지', 1);

INSERT INTO book (book_id, title, author_id)
VALUES(2, '살인자의 기억법', 2);

COMMIT;

-- Complex View로 조회
SELECT * FROM book_detail;

-- Complex View
CREATE OR REPLACE VIEW book_detail
    (book_id, title, author_name, pub_date)
    AS SELECT book_id, title, author_name, pub_date 
        FROM book b, author a
        WHERE b.author_id = a.author_id;
        
SELECT * FROM book_detail;
SELECT * FROM author;

-- Complex View는 갱신이 불가함
UPDATE book_detail SET author_name = '소설가'; -- ERROR

-- VIEW의 삭제
-- book_detail은 book, author 테이블을 기반으로 함
DROP VIEW book_detail; -- VIEW 삭제

SELECT * FROM tab;

-- VIEW 확인을 위한 DICTIONARY
SELECT * FROM USER_VIEWS;
SELECT * FROM USER_OBJECTS;

SELECT object_name, object_type, status FROM USER_OBJECTS
WHERE object_type='VIEW';
