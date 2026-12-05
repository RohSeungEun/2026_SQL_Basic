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
