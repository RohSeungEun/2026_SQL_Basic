-- 2026/12/13 JOIN 기본 개념과 종류 파악 학습
-- 환경: SQL DEVELOPER

---JOIN 정의
-- RDBMS에서 테이블간의 관계를 맺는 방식임.

---JOIN 구분
-- 조인 연산자 구분: 동등조인, 안티조인
-- 조인 대상 구분: 셀프조인
-- 조인 조건 구분: 내부 조인, 외부조인, 세미조인, 카타시안 조인
-- 기타: ANSI 조인

---01. 동등조인(EUQI-JOIN)
--정의: WHERE 절에서 등호 연산자를 사용해 2개 이상 테이블이나 뷰를 연결하는 조인임.

SELECT emp.employee_id, emp.emp_name, emp.department_id, dept.department_id
  FROM employees emp, departments dept
  WHERE emp.employee_id = dept.department_id;

--02. 세미조인(SEMI-JOIN)
--정의: 서브쿼리 이용 => 서브쿼리에 존재하는 데이터만 메인 쿼리에서 추출하는 조인 방법
--특징: IN, EXISTS 연산자를 사용한 조인.
--      서브쿼리에 존재하는 메인 데이터가 여러건 존재하더라도 최종 반환 메인 쿼리에 데이터가 중복이 없다.

--유형 1. EXISTS 연산자를 사용한 세미조인 - 서브 쿼리 내 조인 조건이 명시됨
-- EXISTS 연산자: 서브쿼리가 1개 이상의 행을 "즉시 반환"하면 TRUE, 그렇지 않으면 FALSE를 "즉시 반환"하는 조건 연산자
SELECT department_id, department_name
  FROM departments dept
  WHERE EXISTS(
    SELECT * FROM employees emp 
      WHERE dept.department_id = emp.department_id
      AND emp.salary > 3000)
  ORDER BY dept.department_name;

-- 유형 2. IN 연산자 사용한 세미조인 - 서브 쿼리 내 조인 조건이 명시되지 않음
-- IN 연산자: or 조건으로 변환할 수 있음.
SELECT department_id, department_name
  FROM departments dept
  WHERE dept.department_id IN (
    SELECT emp.employee_id 
      FROM employees emp
      WHERE b.salary > 3000)
  ORDER BY department_name;

-- 유형3. 유형1,2과 달리 일반 조인문 사용 결과 조인 조건 결과가 많아짐.
SELECT dept.department_id, dept.department_name
  FROM departments dept, employees emp
  WHERE dept.department_id = emp.department_id
  AND emp.salary > 3000
  ORDER BY dept.department_name;

---03. 안티 조인(ANTI-JOIN)
--정의: 서브쿼리 테이블에는 없는 메인 쿼리 테이블의 데이터만 추출하는 조인 방식
--특징: 1) NOI IN, NOT EXISTS 연산자를 사용함.

-- 유형 1. NOT IN 사용한 안티 조인 
-- 안티 조인: NOT IN 절 이하 서브쿼리 명시함
SELECT emp.employee_id, emp.emp_name, emp.department_id, dept.department_name
  FROM employees emp, departments dept
  WHERE emp.department_id = dept.department_id
  AMD emp.department_id NOT IN (
    SELECT department_id FROM departments 
      WHERE manger_id IS NULL);

-- 유형 2. NOT EXISTS 연산자 사용한 안티 조인
-- NOT EXISTS 조인 조건이 서브 쿼리 내 존재하고 결과값이 TRUE로 107건 조회되었음.
SELECT count(*) FROM employees emp
  WHERE NOT EXISTS (
    SELECT 1 FROM departments dept
            WHERE emp.department_id = dept.department_id
            AND manger_id IS NULL);

--03. 셀프조인(SELF-JOIN)
--정의: 서로 다른 두 테이블이 아닌 동일한 테이블을 사용하여 조인하는 방법임.

-- 유형1. 동일 부서번호 가진 사원 중 A사원번호가 B사원보다 작은 건 조회 쿼리
SELECT emp.employee_id, emp.emp_name, empl.employee_id, 
       emp1.emp_name, emp.department_id
  FROM employees emp, employees empl
  WHERE emp.department_id < empl.department_id
   AND  emp.department_id = empl.department_id
   AND  emp.department_id = 20;


-- 추가! BIT 배운 내용 셀프조인 추가설명 
-- 자기 자신과 JOIN/ 자기 자신을 두 번이상 호출 -> alias를 사용할 수 밖에 없는 JOIN
SELECT * FROM employees; -- 107명

-- 사원 정보, 매니저 이름을 함께 출력
-- 방법 1.
SELECT emp.employee_id, emp.first_name,
       emp.manager_id, man.employee_id, man.first_name
FROM employees emp 
  JOIN employees man
  ON emp.manager_id = man.employee_id
ORDER BY emp.employee_id;

-- 방법 2.
SELECT emp.employee_id, emp.first_name,
       emp.manager_id, man.employee_id, man.first_name
FROM employees emp, employees man
WHERE emp.manager_id = man.employee_id (+) -- LEFT OUTER join : (+)추가
ORDER BY emp.employee_id;
