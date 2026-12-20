-- 2026/12/19 커서 변수 정의법 학습!

-- 커서 변수
-- 1) 한 개 이상의 쿼리 연결해 사용 가능함.
-- 2) 변수처럼 커서 변수를 함수나 프로시저 매개변수로 전달함.
-- 3) 커서 속성 사용 가능함.


-- 커서 변수 선언
-- 1) 참조용 커서 타입 생성 후 커서 변수를 선언하는 방법. (강한 커서 타입)
-- 2) 오라클 제공 빌트인 커서 타입인 SYS_REFCURSOR 타입(약한 커서 타입)사용함.


-- 1) REF CURSOR(강한 커서 타입)으로 90번 부서 속한 사원명 출력 예제 
DECLARE
    vs_emp_name employees.emp_name%TYPE; -- 사원명 변수 선언

    TYPE emp_dep_curtype IS REF CURSOR;
    emp_dep_curvar emp_dep_curtype;
BEGIN
    -- 커서 변수와 쿼리문 연결 시 OPEN...FOR문 사용
    -- emp_dep_curvar: 커서 변수명
    OPEN emp_dep_curvar FOR SELECT emp_name
        FROM employees 
        WHERE department_id = 90;

    LOOP
        -- 패치작업: 커서변수에서 결과 집합 가져옴. (커서 구성 쿼리 + 변수 연결)
        -- 커서 변수로 결과집합을 vs_emp_name에 할당함.
        FETCH emp_dep_curvar INTO vs_emp_name;

        -- 패치된 결과집합 없으면 loop 탈출함!
        EXIT WHEN emp_dep_curvar%NOTFOUND;

        --사원명 출력
        DBMS_OUTPUT.PUT_LINE(vs_emp_name);
    END LOOP;
END;


-- 2) 빌트인 커서 타입인 SYS_REFCURSOR 90번 부서 속한 사원명 예제 출력
DECLARE
    vs_emp_name employees.emp_name%TYPE; -- 사원명 변수 선언

    --SYS_RECURSOR타입(약한 커서 타입) 변수 선언
    emp_dep_curvar SYS_REFCURSOR;
BEGIN
    -- 커서 변수와 쿼리문 연결 시 OPEN...FOR문 사용
    -- emp_dep_curvar: 커서 변수명
    OPEN emp_dep_curvar FOR SELECT emp_name
        FROM employees 
        WHERE department_id = 90;

    LOOP
        -- 패치작업: 커서변수에서 결과 집합 가져옴. (커서 구성 쿼리 + 변수 연결)
        -- 커서 변수로 결과집합을 vs_emp_name에 할당함.
        FETCH emp_dep_curvar INTO vs_emp_name;

        -- 패치된 결과집합 없으면 loop 탈출함!
        EXIT WHEN emp_dep_curvar%NOTFOUND;

        --사원명 출력
        DBMS_OUTPUT.PUT_LINE(vs_emp_name);
    END LOOP;
END;


-- 커서 변수를 통해 매개변수로 전달하는 예제로 흐름 이해하기.
DECLARE
    -- 1. 약한 커서 타입의 SYS_REFCURSOR 커서 변수 선언
    emp_dep_curvar SYS_REFCURSOR;
    vs_emp_name employees.emp_name%TYPE;

    2. 커서변수를 매개변수로 받는 프로시저 생성 
    PROCEDURE test_cursor_argu (p_curvar IN OUT SYS_REFCURSOR)
    IS
        c_temp_curvar SYS_REFCURSOR;
    BEGIN
        -- 프로시저에서 커서 오픈
        OPEN c_temp_curvar FOR
        SELECT emp_name FROM employees WHERE department_id = 90;
        -- 오픈 커서를 IN OUT 형 매개변수로 만들어 재할당
        p_curvar := c_temp_curvar;
    END;

BEGIN
    -- 프로시저 호출
    test_cursor_argu (emp_dep_curvar);

    -- 3. 전달받은 매개변수로 LOOP문 통해 결과 출력하기.
    LOOP
        -- FETCH문으로 결과집합 vs_emp_name에 할당함.
        FETCH emp_dep_curvar INTO vs_emp_name;
        -- 더이상 결과 집합 없을 시 LOOP문 커서 속성으로 탈출함.
        EXIT WHEN emp_dep_curvar%NOTFOUND;
        -- 사원명 출력함.
        DBMS_OUTPUT.PUT_LINE(vs_emp_name);
    END LOOP;
END;


--- 커서 표현식: SELECT문에서 컬럼 형태로 커서를 사용하는 방법
SELECT dept.department_name,
    CURSOR (SELECT emp.employee_name
              FROM employees emp
              WHERE emp.department_id = dept.department_id) AS empname
    FROM departments dept
   WHERE dept.department_id = 90;

-- 익명블록 + 커서 표현식
DECLARE
    -- 커서 표현식을 사용하여 명시적 커서 선언하기.
    CURSOR my_test_cursor IS
    SELECT dept.department_name,
    CURSOR (SELECT emp.employee_name
              FROM employees emp
              WHERE emp.department_id = dept.department_id) AS empname
    FROM departments dept
    WHERE dept.department_id = 90;
    
    -- 부서명을 받아 오기 위한 변수 선언
    vs_department_name departments.department_name%TYPE;
    -- 위 커서 표현식 결과를 받아 오기 위한 커서 변수 선언
    c_emp_name SYS_REFCURSOR;
    -- 사원명을 받아오기 위한 변수 선언
    vs_employee_name employees.employee_name%TYPE;

BEGIN
    -- 커서 오픈 
    OPEN my_test_cursor;
    -- LOOP문으로 커서 표현식 반환된 결과값 얻기
    LOOP
        FETCH my_test_cursor INTO vs_department_name, c_emp_name;
        EXIT WHEN my_test_cursor%NOTFOUND;
        DBMS_OUTPUT.PUT_LINE('부서명:' || vs_department_name);
        -- 중첩된 명시적 커서문 결과값 얻기
        LOOP
            FETCH c_emp_name INTO vs_emp_name;
            EXIT WHEN c_emp_name%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE('사원명:' || vs_emp_name);
        END LOOP;
    END LOOP;
END;