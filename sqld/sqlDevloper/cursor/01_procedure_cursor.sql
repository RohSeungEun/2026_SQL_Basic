
--- 묵시저 커서- 익명블록 생성
-- 묵시적 커서 정보 참조 시 SQL 시작되는 속성명 참조할 수 있음.

-- 묵시적 커서 속성
-- SQL%FOUND: 결과 집합의 패치 로우 수 1개 이상이면 TRUE 아님 FALSE 반환함.
-- SQL%NOTFOUND: 결과 집합 패치 로우 수 0이면 TRUE, 아님 FALSE 반환함.
-- SQL%ROWCOUNT: 영향 받은 결과 집합의 로우 수 반환, 없음 0을 반환한다.
-- SQL%ISOPEN: 묵시적 커서는 항상 FALSE를 반환함.

DECLARE
    vn_department_id employees.department_id%TYPE := 80;
BEGIN
    UPDATE employees
        SET emp_name = emp_name
    WHERE department_id = vn_department_id;

    -- SQL%ROWCOUNT: 영향 받은 결과 집합의 로우 수 반환, 없음 0을 반환한다.
    DBMS_OUTPUT.PUT_LINE(SQL%ROWCOUNT);
    COMMIT;
END;


--- 명시적 커서 선언 (90번 속한 사원 이름 출력)
DECLARE
    vs_emp_name employees.emp_name%TYPE;
    -- 1. 커서 선언
    CURSOR cur_emp_dep(cp_department_id employees.department_id%TYPE)
    IS
    SELECT emp_name FROM WHERE department_id = cp_department_id;
BEGIN
    -- 2. 커서 열기
    OPEN cup_emp_dep(90);
    -- 반복문
    LOOP
        -- -- 3. 패치 단계 커서 사용
        -- FETCH cur_emp_dep INTO vs_emp_name;
        -- -- 패치된 참조 로우 없으면 0으로 탈출
        -- EXIT WHEN cur_emp_dep%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE(vs_emp_name);
    END LOOP;
    -- 4. 커서 닫기
    CLOSE cur_emp_dep;
END;


-- 커서 사용법
-- 1. 커서 사영시 반드시 먼저 커설 열고 끝나면 닫아야 함.
-- 2. 닫히지 않는 커서 작업은 오버헤드 발생으로 항상 명시적 커서 사용함.
-- 3. %NOT FOUND 속성은 매치된 ROW 없을 때 TRUE 반환하는 점 명시하자.


-- 익명블록 내 커서-FOR문 사용
DECLARE 
    CURSOR cur_emp_dep(cp_department_id employees.department_id%TYPE)
    IS
    -- 부서 이름이 일치할 때만 직원 이름 조회
    SELECT emp_name
        FROM employess
        WHERE department_id = cp_department_id;
BEGIN
    --FOR문 커서 패치 작업 수행
    FOR emp_rec IN cur_emp_dep(90)
    LOOP
        -- 레코드.컬럼명 형태 사용
        DBMS_OUTPUT.PUT_LINE(emp_rec.emp_name);
    END LOOP
END;

--커서&FOR문 사용 시 커서 열고 패치 다을 필요가 없다.
--커서&FOR문 사용 시 코드 간결화 원하는 결과 출력 가능하다.