-- 26/12/12 서브쿼리 재복습
-- 환경: SQL DEVELOPER
-- 목표: 서브쿼리를 공부하면서 SELECT, 연산자 개념 확실히 하자!


---서브 쿼리 정의
-- SQL 문장 내 보조 SELECT문을 사용함.
-- 서브쿼리는 여러 개 사용할 수 있음.

---서브 쿼리 구분
-- 연관성 구분: 연관성 없는 서브쿼리 VS 연관성 있는 서브쿼리
-- 형태 구분: 일반 서브쿼리 절(SELECT절), 인라인 뷰(FROM 절), 중첩쿼리(중첩 절)


--------------------------------------------------------------------
---1.연관성 없는 서브 쿼리: 메인 테이블과 조인 조건이 걸리지 않는 서브쿼리
-- 유형 1: 전 사원 평균 급여 이상 받는 사원 수 조회 쿼리 (단일 행 반환함.)
-- 서브쿼리: SELECT AVG(sarary) FROM employees;
SELECT count(*) FROM employees 
    WHERE sarary >= (SELECT AVG(sarary) FROM employees);

-- 유형 2: 컬럼값이 NULL인 총직원 수 반환하는 쿼리 (여러 행 반환함.)
-- 서브 쿼리: (SELECT department_id FROM departments WHERE parent_id IS NULL);
SELECT count(*) FROM employees
  WHERE department_id IN 
    (SELECT department_id FROM departments
      WHERE parent_id IS NULL);

-- 유형 3: 직원아이디, 직업 아이디 컬럼 값과 같은 건을 직원 테이블에서 반환하는 쿼리
SELECT employee_id, job_id FROM employees
  WHERE (employees_id, job_id) IN 
    (SELECT employee_id, job_id FROM job_history);
-- 동시에 2개이상의 컬럼값과 같은 값을 찾아서 반환함.
-- IN 앞에 컬럼개수와 서브 쿼리 반환하는 컬럼 개수, 유형은 같아야 함.

--- 추가: UPDATE/DELETE문에서도 서브쿼리는 가능하다.
-- 유형 1: 전 사원 급여를 평균 급여 계산 쿼리
UPDATE employees SET salary = (
    SELECT AVG(salary) FROM employees);

-- 유형 2: 평균 급여보다 많이 받는 직원 계산 삭제 쿼리
DELETE employees WHERE salary >=
  (SELECT AVG(salary) FROM employees);


----------------------------------------------------------
-- 연관성 있는 서브쿼리: 메인 테이블과 조인 조건이 걸리는 서브쿼리

-- 유형 1: 부서테이블 부서 번호와 job_history 부선 번호가 같은 컬럼 건을 조회
SELECT dept.department_id, dept.department_name
  FROM departments dept
  WHERE EXISTS (SELECT 1 FROM job_history job
    WHERE dept.department_id = job.department_id);

-- 유형 2 : 메인 쿼리: 사번 부서 번호 조회 / 서브쿼리: 사원명, 부서명으로 4개 컬럼값으로 조회함.
-- JOB_HISTORY: 사번, 부서 번호 컬럼만 있음.
-- SELECT 절 내 여러개 서브쿼리 넣을 수 있음.
SELECT job.emplyoee_id, (
    SELECT b.emp_name FROM employees b
      WHERE job.employee_id = b.employee_id) AS emp_name,
       job.department_id, (
    SELECT b.department_name FROM departments b
      WHERE job.department_id = b.department_id) AS dep_name,
  FROM job_history job;


-- 유형 3. 평균 급여 부서를 받는 사원 속한 부서를 추출 쿼리
SELECT dept.department_id, dept_department_name
  FROM departments dept
  WHERE EXISTS (SELECT 1
    FROM employees emp 
    WHERE dept.department_id = emp.employees_id
      AND emp.salary > (SELECT AVG(salary) FROM employees));
