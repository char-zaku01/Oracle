-- [ 프로시져 연습 ]
-- 문제1) SCOTT 사원의 연봉을 출력하는 프로시져를 저장하고, 사용하시오.
-- 프로시져 생성
create procedure p_emp01 is 
    -- 변수 선언
    v_salary emp.salary%type;
begin
    -- 실행부
    select salary into v_salary
    from emp
    where ename = 'SCOTT';
    
    dbms_output.put_line(v_salary);
end;
/

-- 프로시저 실행
execute p_emp01;

-- 프로시저 정보 확인
-- object_name: 프로시저명, object_type: 프로시저 타입 -> 프로시져의 내용은 확인이 불가
select * from user_procedures;

-- 프로시져 내용 확인
-- name: 프로시저명, type: 프로시저 타입
select * from user_source;
select * from user_source where name = 'P_EMP01';

-- 프로시저 삭제
drop procedure p_emp01;

-- 문제2) 사번이 7499인 사원의 사번, 사원명, 연봉을 확인하는 프로시저를 작성하고, 실행하시오.
-- 프로시저명: p_emp02
-- 프로시저의 정보와 내용을 확인하시오.

create procedure p_emp02 is
    v_eno emp.eno%type;
    v_ename emp.ename%type;
    v_salary emp.salary%type;
    
begin
    select eno, ename, salary into v_eno, v_ename, v_salary
    from emp
    where eno = 7499;
    
    dbms_output.put_line(v_eno|| v_ename || v_salary);



end;
/
execute p_emp02;
select * from user_procedures where object_name in ('P_EMP02');
select * from user_source where name = 'P_EMP02';

-- 문제 3번) 사원명을 입력하여 연봉을 확인하는 프로시져를 생성하고, 사용하시오.
-- 프로시져를 
create or replace procedure p_emp03(v_ename in emp.ename%type) is
    v_salary emp.salary%type;
begin
    select salary into v_salary
    from emp
    where ename = v_ename;

    dbms_output.put_line(v_ename || v_salary);
end;
/

execute p_emp03('ALLEN');
select * from user_procedures where object_name = 'P_EMP03';
select * from user_source where name = 'P_EMP03';

-- 문제4)사원번호를 입력하여, 사원의 사번, 사원명, 업무, 연봉을 확인하는 프로시저를 생성하고, 사용하시오.
-- 프로시저명: p_emp04
-- 프로시저의 정보와 내용을 확인하시오.

create or replace procedure p_emp04(v_eno in emp.eno%type) is
    v_eno emp.eno%type;
    v_ename emp.ename%type;
    v_job emp.job%type;
    v_salary emp.salary%type;

begin
    select eno, ename, job, salary into v_eno, v_ename, v_job, v_salary
    from emp
    where eno = v_eno;

    dbms_output.put_line(v_emp.eno || v_emp.ename || v_emp.job || v_emp.salary);
end;
/

execute p_emp04(7499);
select * from user_procedures where object_name = 'P_EMP04';

-- 문제5) 사원명을 입력하여, 연봉을 리턴하는 프로시저를 생성하고,사용하시오.
-- 사원명: 입력 매개변수, 연봉:출력 매개변수
create or replace procedure p_emp05(
    -- 입력과 출력에 대한 매개변수
    v_ename in emp.ename%type,
    v_salary out emp.salary%type
) is
    -- 일반 변수   
    
begin
    select salary into v_salary
    from emp
    where ename = v_ename;
end;
/

-- < 프로시저의 출력 매개변수 값을 출력하는 방법 >
-- 1단계: 변수 선언
var v_salary number;
-- 2단계: 프로시져 실행 (입력 매개변수와 출력매개변수를 지정)
-- 출력 변수 앞에는 :을 붙여야 함
execute p_emp05('SMITH', :v_salary);
-- 3단계: 변수값을 출력
print v_salary;


-- 문제6) 사번을 입력하여, 사원의 사번, 사원명, 업무, 연봉을 리턴하는 프로시저를 생성하고, 사용하시오.
-- 입력 매개변수: 사번
-- 출력 매개변수: 사번,사원명,업무,연봉
-- 프로시저의 정보와 내용을 확인하시오.
create or replace procedure p_emp06(
    v_eno_in in emp.eno%type,
    v_eno_out out emp.eno%type,
    v_ename_out out emp.ename%type,
    v_job_out out emp.job%type,
    v_salary_out out emp.salary%type
)is

begin
    select eno, ename, job, salary 
    into v_eno_out, v_ename_out, v_job_out, v_salary_out
    from emp
    where eno = v_eno_in;

end;
/

var v_eno_out number;
var v_ename_out varchar2(13);
var v_job_out varchar2(13);
var v_salary_out number;

execute p_emp06(7902, :v_eno_out, :v_ename_out, :v_job_out, :v_salary_out);

print v_eno_out;
print v_ename_out;
print v_job_out;
print v_salary_out;



























































