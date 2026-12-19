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