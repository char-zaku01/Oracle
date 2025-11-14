-- [ PL/SQL ]

-- 문제1) 'Welcome to PL/SQL!'을 출력하시오.
-- PL/SQL을 사용하기 전에 최초 1번만 set serveroutput on; 명령을 실행해야 함.
-- dbms_output.put_line() 출력함수를 사용하기 위함
set serveroutput on;

begin 
    dbms_output.put_line('Welcome to PL/SQL');
end;
/

-- 변수 활용
-- 문제2) 사번이 7788이고, 사원명이 SCOTT인 사원의 사번과 사원명을 출력하시오.
declare
    -- 변수선언, 초기화
    v_eno number(4) := 7788;
    v_ename varchar2(10);
begin
    -- 변수의 값을 대입
    -- v_eno := 7788;
    v_ename := 'SCOTT';
    dbms_output.put_line('사번:'||v_eno||'사원명:'||v_ename);
end;
/

create table dept as select * from department;

-- 문제3) SCOTT 사원의 연봉이 3000이고, 세금 10%를 공제한 실질 연봉을 출력하시오.
-- 변수: v_ename(사원명), v_salary(기본연봉), v_salary2(실질연봉)
-- 상수: v_tax(세금): 전체 4자리, 소숫점 2자리 -> 상수는 선언과 동시에 초기화를 해야 한다.
-- 출력화면: SCOTT 사원의 실질연봉은 2700 입니다.
declare
    -- 변수 선언 방법 1번 -> 스칼라 타입으로 선언
    -- v_ename varchar2(10);
    -- v_salary number(7,2);
    -- v_salary2 number(7,2);
    
    -- 변수 선언 방법 2번 -> 레퍼런스 타입으로 선언(1개 컬럼을 참조)
    v_ename emp.ename%type;
    v_salary emp.salary%type;
    v_salary2 emp.salary%type;
    
    -- 상수
    v_tax constant number(4,2) := 0.1;
begin
    v_ename := 'SCOTT';
    v_salary := 3000;
    --v_tax := 0.1;
    v_salary2 := v_salary - v_tax * v_salary;
    dbms_output.put_line(v_ename || '사원의 실질연봉은 ' || v_salary2 || '입니다.');
end;
/

-- 문제3) SCOTT 사원의 연봉이 3000이고, 세금 10%를 공제한 실질 연봉을 출력하시오.
-- 변수: v_ename(사원명), v_salary(기본연봉), v_salary2(실질연봉)
-- 상수: v_tax(세금): 전체 4자리, 소숫점 2자리 -> 상수는 선언과 동시에 초기화를 해야 한다.
-- 출력화면: SCOTT 사원의 실질연봉은 2700 입니다.
declare
    -- 변수 선언 3번 방법 -> rowtype으로 사용하는 방법
    v_emp emp%rowtype;
    v_salary2 emp.salary%type;
    -- 상수
    v_tax constant number(4,2) := 0.1;
begin
    -- 값을 대입
    v_emp.ename := 'SCOTT';
    v_emp.salary := 3000;
    v_salary2 := v_emp.salary - v_tax * v_emp.salary;
    dbms_output.put_line(v_emp.ename || '사원의 실질연봉은 ' || v_salary2 || '입니다.');
end;
/

-- 문제4) 10번 부서의 부서명인 ACCOUNTING, 지역명인 서울을 출력하시오.
-- 3개의 변수 사용법을 활용하시오.
-- 부서명은 not null dept dname nn 지역명은 default
-- 변수는 dept 테이블을 참고하여 선언하시오.

declare
    dno number(2);
    dname varchar2(14) not null := '영업부'; 
    loc varchar2(13) default '서울';
begin
    dno := 10;
    dname := '영업부';
    loc := '서울';
    dbms_output.put_line('부서번호:'||dno|| ' 부서명:'||dname||' 지역명:'||loc);
end;
/

declare
    dno dept.dno%type;
    dname dept.dname%type not null := '영업부';
    loc dept.loc%type default '서울';
begin
    dno := 10;
    dname := '영업부';
    loc := '서울';
    dbms_output.put_line('부서번호:'||dept.dno|| ' 부서명:'||dept.dname||' 지역명:'||dept.loc);
end;
/

-- 3번 방법 -> rowtype
-- rowtype일 때는 각각의 변수의 설정을 따로 할 수 없음.
-- not null과 default는 설정할 수 없음.
declare
    v_dept dept%rowtype;

begin
    v_dept.dno := 10;
    v_dept.dname := '영업부';
    v_dept.loc := '서울';
    dbms_output.put_line('부서번호:'||v_dept.dno|| ' 부서명:'||v_dept.dname||' 지역명:'||v_dept.loc);
end;
/

-- 문제5) 30번 부서의 부서번호 부서명 지역명을 dept 테이블을 사용하여 출력하시오.
-- SQL문 사용

-- 1번 - 스칼라 변수
declare
    v_dno number(2);
    v_dname varchar2(14);
    v_loc varchar2(13);
begin
    -- SQL문 활용
    -- into절을 사용하여 테이블로부터 얻어온 값을 변수에 대입
    select dno,dname,loc into v_dno, v_dname, v_loc
    from dept
    where dno = 30;
    dbms_output.put_line(v_dno||','||v_dname||','||v_loc);
end;
/
-- 2번 - 레퍼런스 타입 변수(type)
declare
    v_dno dept.dno%type;
    v_dname dept.dname%type;
    v_loc dept.loc%type;
begin
    -- SQL문 활용
    -- into절을 사용하여 테이블로부터 얻어온 값을 변수에 대입
    select dno,dname,loc into v_dno, v_dname, v_loc
    from dept
    where dno = 30;
    dbms_output.put_line(v_dno||','||v_dname||','||v_loc);
end;
/


-- 3번 - 레퍼런스 타입 변수(rowtype)
declare
    v_dept dept%rowtype;
begin
    -- SQL문 활용
    -- into절을 사용하여 테이블로부터 얻어온 값을 변수에 대입
    select dno,dname,loc into v_dept.dno, v_dept.dname, v_dept.loc
    from dept
    where dno = 30;
    dbms_output.put_line(v_dept.dno||','||v_dept.dname||','||v_dept.loc);
end;
/

-- 문제6) ALLEN 사원의 모든 정보를 EMP 테이블을 사용하여 출력하시오
-- SQL문을 사용하시오
-- 1번 스칼라 타입
declare
    v_eno number(4);
    v_ename varchar2(10);
    v_job varchar2(9);
    v_manager number(4);
    v_hiredate date;
    v_salary number(7,2);
    v_commission number(7,2);
    v_dno number(2);
    
begin
    select eno, ename, job, manager, hiredate, salary, commission, dno 
    into v_eno, v_ename, v_job, v_manager, v_hiredate, v_salary, v_commission, v_dno
    from emp
    where ename = 'ALLEN';
    dbms_output.put_line(v_eno||','||v_ename||','||v_job||','||v_manager||','||v_hiredate||','||v_salary||','||v_commission||','||v_dno);
end;
/

-- 2번 레퍼런스 타입(type)
declare
    v_eno emp.eno%type;
    v_ename emp.ename%type;
    v_job emp.job%type;
    v_manager emp.manager%type;
    v_hiredate emp.hiredate%type;
    v_salary emp.salary%type;
    v_commission emp.commission%type;
    v_dno emp.dno%type;
begin
    select eno, ename, job, manager, hiredate, salary, commission, dno 
    into v_eno, v_ename, v_job, v_manager, v_hiredate, v_salary, v_commission, v_dno
    from emp
    where ename = 'ALLEN';
    dbms_output.put_line(v_eno||','||v_ename||','||v_job||','||v_manager||','||v_hiredate||','||v_salary||','||v_commission||','||v_dno);
end;
/


-- 3-1번 레퍼런스 타입(row type)
declare
    v_emp emp%rowtype;
begin
    select eno, ename, job, manager, hiredate, salary, commission, dno 
    into v_emp.eno, v_emp.ename, v_emp.job, v_emp.manager, v_emp.hiredate, v_emp.salary, v_emp.commission, v_emp.dno
    from emp
    where ename = 'ALLEN';
    dbms_output.put_line(v_emp.eno||','||v_emp.ename||','||v_emp.job||','||v_emp.manager||','||v_emp.hiredate||','||v_emp.salary||','||v_emp.commission||','||v_emp.dno);
end;
/


-- 3-2번 레퍼런스 타입(row type)
declare
    v_emp emp%rowtype;
begin
    select * into v_emp
    from emp
    where ename = 'ALLEN';
    dbms_output.put_line(v_emp.eno||','||v_emp.ename||','||v_emp.job||','||v_emp.manager||','||v_emp.hiredate||','||v_emp.salary||','||v_emp.commission||','||v_emp.dno);
end;
/



















































































