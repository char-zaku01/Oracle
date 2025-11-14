-- 문제6) 사번을 입력하여, 사원의 사번, 사원명, 업무, 연봉을 리턴하는 프로시저를 생성하고, 사용하시오.
-- 입력 매개변수: 사번
-- 출력 매개변수: 사번,사원명,업무,연봉
-- 프로시저의 정보와 내용을 확인하시오.
create or replace procedure p_emp06(
    v_eno out emp.eno%type,
    v_ename out emp.ename%type,
    v_job out emp.job%type,
    v_salary out emp.salary%type
)is

begin
    select eno, ename, job, salary 
    into v_eno, v_ename, v_job, v_salary
    from emp
    where eno = v_eno;

end;
/

-- 1.변수 선언
var v_eno number;
var v_ename varchar2;
var v_job varchar2;
var v_salary number;

-- 2.프로시져 실행
-- 리턴받는 변수앞에는 :을 붙인다.
execute p_emp06(7902, :v_eno, :v_ename, :v_job, :v_salary);

-- 3. 변수 출력
print v_eno;
print v_ename;
print v_job;
print v_salary;

-- < 프로시저를 사용하는 방법 2번 : PL/SQL을 활용 >
-- PL/SQL 안에서 프로시져를 실행할 때는 execute를 사용하지 않음.
-- PL/SQL 안에서 프로시저를 실행할 때는 출력 매개변수 앞에 : 을 생략함.
declare
    v_emp emp%rowtype;

begin
    v_emp.eno := &eno;
    p_emp06(v_emp.eno, v_emp.ename, v_emp.job, v_emp.salary);
    dbms_output.put_line(v_emp.eno || v_emp.ename || v_emp.job || v_emp.salary);

end;
/

-- 문제7) 업무를 입력하여 업무에 해당하는 모든 사원의 사번, 사원명, 업무, 부서번호, 부서명을 출력하는 프로시저를 작성하고, 사용하시오.
-- 타이틀을 작성하고, 업무에 해당하는 사원수로 출력하시오.
-- 레코드, 커서, 반복문을 사용하시오..
-- 입력한 업무에 해당하는 사원이 없을 때는 예외처리를 하시오.
-- 프로시저의 사용은 2가지 방법으로 활용하시오.
-- 프로시져명 : p_job
-- 레코드명 : JOB_RECORD
-- 예외명: zero_rows_exception

create or replace procedure p_job(v_job in emp.job%type) is    
    type JOB_RECORD is record (
        eno emp.eno%type,
        ename emp.ename%type,
        job emp.job%type,
        dno dept.dno%type,
        dname dept.dname%type
    );
    
    -- 레코드 변수
    r_job JOB_RECORD;
    v_cnt number := 0;
    
    -- 커서
    cursor c1 is
    select eno, ename, job, e.dno, dname
    -- into r_job.eno, r_job.ename, r_job.job, r_job.dno, r_job.dname
    from emp e inner join dept d
    on e.dno = d.dno
    where job = v_job;
    
    -- 사용자 예외 정의
    zero_rows_exception exception;
    
begin

    --예외 처리
    open c1;
        fetch c1 into r_job;
        if c1%notfound then
            raise zero_rows_exception;
        end if;
    close c1;
    
    -- basic loop
    /*
    open c1;
    loop
        fetch c1 into r_job;
        exit when c1%notfound;
        dbms_output.put_line(r_job.eno ||'|'|| r_job.ename ||'|'|| r_job.job ||'|'|| r_job.dno ||'|'|| r_job.dname);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
    */
    -- while loop
    /*
    open c1;
    while c1%isopen loop
        fetch c1 into r_job;
        exit when c1%notfound;
        dbms_output.put_line(r_job.eno ||'|'|| r_job.ename ||'|'|| r_job.job ||'|'|| r_job.dno ||'|'|| r_job.dname);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
    */
    -- for loop
    for r_job in c1 loop
        
        dbms_output.put_line(r_job.eno ||'|'|| r_job.ename ||'|'|| r_job.job ||'|'|| r_job.dno ||'|'|| r_job.dname);
    end loop;
exception
    when zero_rows_exception then dbms_output.put_line('해당 업무는 존재하지 않습니다.');
    when others then dbms_output.put_line(sqlerrm);
end;
/

-- < 프로시저 사용 1 >
execute p_job('&job');


-- < 프로시저 사용 2 >
begin
    dbms_output.put_line('조회할 부서를 입력해 주세요');
    p_job('&job');
end;
/


-- 문제8) 입사년도를 입력하여, 입사년도가 같은 사원의 사번, 사원명, 업무, 입사일, 부서번호, 부서명, 지역명을 출력하는 프로시저를 작성하고 사용하시오.
-- 입사일을 기준으로 오름차순, 입사일이 같을 때는 사번순으로 출력하시오.
-- 입사년도에 따른 사원수를 출력하시오.
-- 입력한 년도에 해당하는 데이터가 없을 때에 대한 예외를 처리하시오.
-- 레코드, 커서, 반복문을 사용하시오
-- 년도를 입력할 때 2가지의 입력방식을 모두 처리할수 있도록하시오. ex)1981 or 81, 2025 or 25
-- 프로시저를 2가지 방법으로 실행하시오.
-- 프로시저의 정보와 내용을 확인하시오.
-- 프로시저명: p_hiredate
-- 레코드명: HIREDATE_RECORD
-- 사용자 예외명: no_hiredate_exception

create or replace procedure p_hiredate(v_year varchar2) is
    type HIREDATE_RECORD is record (
        eno emp.eno%type,
        ename emp.ename%type,
        job emp.job%type,
        hiredate emp.hiredate%type,
        dno emp.dno%type,
        dname dept.dname%type,
        loc dept.loc%type
    );
    
    r_hrd HIREDATE_RECORD;
    v_cnt number := 0;
    
    -- 사용자 예외
    no_hiredate_exception exception;
    
    -- 커서
    cursor c1 is
    select eno, ename, job, hiredate, e.dno, dname, loc
    -- into r_hrd.eno, r_hrd.ename, r_hrd.job, r_hrd.hiredate, r_hrd.dno, r_hrd.dname, r_hrd.loc
    from emp e inner join dept d
    on e.dno = d.dno
    where substr(hiredate,1,2) = v_year
    order by hiredate, eno;
    
begin
    -- 예외 처리
    
    open c1;
        fetch c1 into r_hrd;
        if c1%rowcount = 0 then
            raise no_hiredate_exception;    
        end if;
    close c1;

    -- basic loop
    /*
    open c1;
    loop
        fetch c1 into r_hrd;
        exit when c1%notfound;
        dbms_output.put_line(r_hrd.eno ||'|'|| r_hrd.ename ||'|'|| r_hrd.job ||'|'|| r_hrd.hiredate ||'|'|| r_hrd.dno ||'|'|| r_hrd.dname ||'|'|| r_hrd.loc);
    end loop;
        dbms_output.put_line(v_year|| '년도 사원수:' || c1%rowcount);
    close c1;
    */

    -- while loop
    /*
    open c1;
    while c1%isopen loop
        fetch c1 into r_hrd;
        exit when c1%notfound;
        dbms_output.put_line(r_hrd.eno ||'|'|| r_hrd.ename ||'|'|| r_hrd.job ||'|'|| r_hrd.hiredate ||'|'|| r_hrd.dno ||'|'|| r_hrd.dname ||'|'|| r_hrd.loc);
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
    */
    
    -- for loop
    
    for r_hrd in c1 loop
    v_cnt := v_cnt + 1;
        dbms_output.put_line(r_hrd.eno ||'|'|| r_hrd.ename ||'|'|| r_hrd.job ||'|'|| r_hrd.hiredate ||'|'|| r_hrd.dno ||'|'|| r_hrd.dname ||'|'|| r_hrd.loc);
    end loop;
    
    -- 예외처리
    if v_cnt = 0 then
        raise no_hiredate_exception;
    else
      dbms_output.put_line('사원수:' || v_cnt);  
    end if;
    
exception
    when no_hiredate_exception then dbms_output.put_line('해당 날짜에 입사한 사원은 없습니다.');
    when others then dbms_output.put_line(sqlerrm);
end;
/
-- < 프로시저 사용 1 >
execute p_hiredate('&year');


-- < 프로시저 사용 2 > -> 장점: 다양한 프로그래밍의 계산식을 활용할 수 있음.
declare
    v_year varchar2(4);      
begin
    dbms_output.put_line('조회할 날짜를 입력해 주세요');
    v_year := '&year';
    
    -- 입력년도 처리
    if length(v_year) = 4 then
        v_year := substr(v_year,3,2);
    end if;
    
    p_hiredate(v_year);
end;
/

-- ################################################################
-- [ 함수 ]
-- 문제1) 시원명을 입력하여 사원의 연봉을 리턴하는 함수를 생성하고,사용하시오.
/*
create or replace function fn_emp01(v_ename emp.ename%type)
    return emp.salary%type
    is
    v_salary emp.salary%type;
    
    -- 사용자 정의 예외
    --no_ename_exception exception;
begin
    select salary into v_salary
    from emp
    where ename = upper(v_ename);
    return v_salary;

end;
/
*/

-- < 예외처리를 한 함수 >
-- 기본적으로 함수에서 예외처리를 하지 않음, 리턴값을 가지기 때문
create or replace function fn_emp01(v_ename emp.ename%type)
    return emp.salary%type
    is
    v_salary emp.salary%type;

begin
    -- 예외 처리
    begin
        select salary into v_salary
        from emp
        where ename = upper(v_ename);
    exception
        when no_data_found then v_salary := 0;
    end;
    
    return v_salary;
end;
/

-- 데이터 사전에서 함수 확인
-- 함수만을 따로 확인하는 데이터 사전은 존재하지 않음.
-- user_objects: 모든 객체를 확인
select * from user_objects where object_name like '%FN%';
select * from user_source where name = 'FN_EMP01';

-- 삭제
drop function fn_emp01;

-- < 함수를 실행하는 방법 1번 >
-- 리턴하는 값을 받는 변수 앞에는 : 을 사용해야 함.
var v_salary number;
execute :v_salary := fn_emp01('SCOTT');

-- 변수값 출력
print v_salary;

-- < 함수를 사용하는 방법 2번: PL/SQL에서 사용 >
-- execute 명령을 사용하지 않음.
-- 대입하는 변수명 앞에 : 을 사용하지 않음.
declare
    v_ename emp.ename%type;
    v_salary emp.salary%type;
    
begin
    dbms_output.put_line('--- 사원명을 입력하시오 ---');
    v_ename := upper('&ename');
    v_salary := fn_emp01(v_ename);
    dbms_output.put_line(v_ename ||' 사원의 연봉 : '|| v_salary);
end;
/

-- < 함수를 사용하는 방법 3번: SQL문 안에서 사용할 수 있음 >
select fn_emp01('KING') from dual;
select fn_emp01('&ename') from dual;


-- 문제2) 사번을 입력하여, 사원의 업무에 따른 보너스를 리턴하는 함수를 생성하고 사용하시오.
-- 보너스는 SALESMAN은 연봉의 30%, MANAGER는 연봉의 25%, ANALYST는 연봉의 20%,
-- CLERK는 연봉의 15%, PRESIDENT는 연봉의 10%, 나머지는 연봉의 5%로 계산하시오.
-- 조건문을 사용하시오 (if문, case문)
-- 총연봉의 내림차순, 총연봉이 같을 때는 사번순으로 출력하시오.
-- 함수명: fn_emp02

create or replace function fn_emp02(v_eno emp.eno%type)
    return number
    is
    v_job emp.job%type;
    v_salary emp.salary%type;
    v_bonus number(7,2);

begin
    
    select job, salary into v_job, v_salary
    from emp
    where eno = v_eno;

    -- if문
    /*
    if v_job = 'SALESMAN' then v_bonus := v_salary * 0.3;
    elsif v_job = 'MANAGER'then v_bonus := v_salary * 0.25;
    elsif v_job = 'ANALYST' then v_bonus := v_salary * 0.20;
    elsif v_job = 'CLERK' then v_bonus := v_salary * 0.15;
    else v_bonus := v_salary * 0.1;
    end if;
    */
    
    -- case 문
    case
    when v_job = 'SALESMAN' then v_bonus := v_salary * 0.3;
    when v_job = 'MANAGER' then v_bonus := v_salary * 0.25;
    when v_job = 'ANALYST' then v_bonus := v_salary * 0.20;
    when v_job = 'CLERK' then v_bonus := v_salary * 0.15;
    when v_job = 'PRESIDENT' then v_bonus := v_salary * 0.1;
    
    end case;
    
    return v_bonus;
end;
/

select * from user_objects where object_name like 'FN%';
select * from user_source where name = 'FN_EMP02';

var v_bonus number;
execute :v_bonus := fn_emp02(&eno);
print v_bonus;

-- < PL/SQL 조건 SQL문의 조건 >
-- 함수를 사용하여 사번, 사원명, 연봉, 성과급, 보너스, 총연봉을 출력하시오.
-- 성과급이 없을 때는 0으로 출력하시오.
-- 총연봉은 연봉, 성과급, 보너스를 더하여 계산하시오.


-- 함수 사용 2 - PL/SQL문
-- 2-1) 사번을 입력하여 사원의 보너스를 출력하시오.
declare
    v_eno emp.eno%type;
begin
    dbms_output.put_line('--- 사원번호를 입력하시오.---');
    v_eno := &eno;
    dbms_output.put_line(v_eno || '번 사원의 보너스: ' || fn_emp02(v_eno));
exception
    when NO_DATA_FOUND then dbms_output.put_line(v_eno || ' 번 사원은 존재하지 않습니다.');
end;
/

-- 2-2. 사번을 입력하여 사원의 사번, 사원명, 연봉, 성과급, 보너스, 총연봉을 출력하시오.
-- 보너스는 fn_emp02 함수를 사용하시오.
-- 타이틀을 출력하시오.
-- 입력한 사번이 없는 경우에 대해 예외 처리를 하시오.
declare 
    v_emp emp%rowtype;
    v_bonus number(7,2);
    v_sum number(7,2);
begin
    dbms_output.put_line('--- 사원번호를 입력하시오.---');
    v_emp.eno := &eno;
    
    select * into v_emp
    from emp
    where eno = v_emp.eno;
    
    -- 보너스, 총연봉
    -- v_emp.commission := nvl(v_emp.commission);
    v_bonus := fn_emp02(v_emp.eno);
    v_sum := v_emp.salary + nvl(v_emp.commission, 0) + v_bonus;
    
    dbms_output.put_line('ENO | ENAME | SALARY | COMM | BONUS | SUM');
    dbms_output.put_line('-----------------------------------------');
    dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| nvl(v_emp.commission, 0) ||'|'|| v_bonus ||'|'|| v_sum);
exception
    when NO_DATA_FOUND then dbms_output.put_line(v_emp.eno || '번 사원은 존재하지 않습니다.');
    
end;
/

-- 2-3) 모든 사원의 사번, 사원명, 연봉, 성과급, 보너스, 총연봉을 출력하시오.
-- 전체 사원수를 출력하시오.
-- 반복문과 커서를 사용하시오.
-- 총연봉의 내림차순, 총연봉이 같을 때는 사번순으로 출력하시오.

declare
    v_emp emp%rowtype;
    v_bonus number(7,2);
    v_sum number(7,2);
    
    
    cursor c1 is
    select * into v_emp
    from emp
    order by v_sum desc, eno;
    v_cnt number := 0;
    
    
begin
    
    -- basic loop
    /*
    open c1;
    loop
    fetch c1 into v_emp;
    
    v_bonus := fn_emp02(v_emp.eno);
    v_sum := round(v_emp.salary + nvl(v_emp.commission, 0) + v_bonus,0);
    
    exit when c1%notfound;
        dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| nvl(v_emp.commission,0) ||'|'|| v_bonus ||'|'|| v_sum);
    
    end loop;
       dbms_output.put_line('사원수:' || c1%rowcount); 
    close c1;
    */
    
    -- while loop
    /*
    open c1;
    while c1%isopen loop
        fetch c1 into v_emp;
        if c1%found then
            v_bonus := fn_emp02(v_emp.eno);
            v_sum := round(v_emp.salary + nvl(v_emp.commission, 0) + v_bonus,0);
            dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| nvl(v_emp.commission,0) ||'|'|| v_bonus ||'|'|| v_sum);
        end if;
    exit when c1%notfound;
        
    
    end loop;
       dbms_output.put_line('사원수:' || c1%rowcount); 
    close c1;
    
    */
    
    -- for loop
    for v_emp in c1 loop
        v_cnt := v_cnt + 1;
        v_bonus := fn_emp02(v_emp.eno);
        v_sum := round(v_emp.salary + nvl(v_emp.commission, 0) + v_bonus,0);
            dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| nvl(v_emp.commission,0) ||'|'|| v_bonus ||'|'|| v_sum);
    end loop;
       dbms_output.put_line('사원수:' || v_cnt); 
    
end;
/

-- 2-4) 업무를 입력하여, 업무, 사번, 사원명, 연봉, 성과급, 총연봉, 부서번호, 부서명을 출력하시오.
-- 보너스는 fn_emp02() 함수를 사용하시오.
-- 타이틀을 출력하시오
-- 사원수를 출력하시오
-- 반복문과 커서를 사용하시오.

declare
    v_emp emp%rowtype;
    v_bonus number(7,2);
    v_sum number(7,2);
    v_dname dept.dname%type;
    v_cnt number;
    
    cursor c1(c_job emp.job%type) is
    select job, eno, ename, salary, commission, e.dno, dname
    from emp e inner join dept d
    on e.dno = d.dno
    where job = c_job;
    
begin
    v_emp.job := '&job';
    open c1(v_emp.job);
    loop
        fetch c1 into v_emp.eno, v_emp.ename, v_emp.job, v_emp.salary, v_emp.commission, v_emp.dno, v_dname;
        exit when c1%notfound;
        v_bonus := fn_emp02(v_emp.eno);
        v_sum := round(v_emp.salary + nvl(v_emp.commission, 0) + v_bonus,0);
        
        dbms_output.put_line(v_emp.job ||'|'|| v_emp.eno||'|'||v_emp.ename||'|'||v_emp.salary
        ||'|'||nvl(v_emp.commission,0)||'|'||v_bonus||'|'||v_sum||'|'||v_emp.dno||'|'||v_dname);
    end loop;
    close c1;
end;
/

-- 함수 사용 3 - SQL문
-- 3-1. 전체 사원
select eno, ename, job, salary, nvl(commission,0) COMM, fn_emp02(eno) BONUS, salary + nvl(commission,0)+fn_emp02(eno) SUM
from emp
order by SUM desc, eno;

-- 3-2. 특정 업무를 담당하는 사원의 정보
select eno, ename, job, salary, nvl(commission,0) COMM, fn_emp02(eno) BONUS, salary + nvl(commission,0)+fn_emp02(eno) SUM
from emp
where job = '&job'
order by SUM desc, eno;

-- 3-3. 특정 부서에서 근무하는 사원의 정보

select eno, ename, job, salary, nvl(commission,0) COMM, fn_emp02(eno) BONUS, salary + nvl(commission,0)+fn_emp02(eno) SUM
from emp
where dno = &dno
order by SUM desc, eno;


-- 문제3) 사번을 입력하여, 해당 사원의 연봉에 따른 세금을 계산하는 함수를 생성하고, 사용하시오.
-- 세금 계산은 연봉이 5000이상이면 연봉의 25%, 4000이상이면 5000미만이면 20%, 3000 이상 4000미만이면 15%, 2000이상 3000미만이면 10%,
-- 1000이상 2000미만이면 5%, 1000미만이면 2%의 세금을 부가하시오.
-- if문과 case문을 사용하시오.
-- 함수명: fn_tax
-- 변수명: v_tax
-- 생성한 함수의 정보와 내용을 확인하시오.

-- 3가지 방법으로 함수를 사용하여 사번, 사원명, 연봉, 세금을 출력하시오.(execute, PL/SQL, SQL문)

create or replace function fn_tax(v_eno emp.eno%type)
    return number
    is
    v_salary emp.salary%type;
    v_tax number(7,2);
    
begin
    select salary into v_salary
    from emp
    where eno = v_eno;
    
    -- case
    /*
    case
    when v_salary >= 5000 then v_tax := v_salary * 0.25;
    when v_salary between 4000 and 5000 then v_tax := v_salary * 0.2;
    when v_salary between 3000 and 4000 then v_tax := v_salary * 0.15;
    when v_salary between 2000 and 3000 then v_tax := v_salary * 0.10;
    when v_salary between 1000 and 2000 then v_tax := v_salary * 0.05;
    else v_tax := v_salary * 0.02;
    end case;
    */
    
    -- if
    
    if v_salary >= 5000 then v_tax := v_salary * 0.25; 
    elsif v_salary between 4000 and 5000 then v_tax := v_salary * 0.2;
    elsif v_salary between 3000 and 4000 then v_tax := v_salary * 0.15;
    elsif v_salary between 2000 and 3000 then v_tax := v_salary * 0.10;
    elsif v_salary between 1000 and 2000 then v_tax := v_salary * 0.05;
    else v_tax := v_salary * 0.02;
    end if;
    
    return v_tax;
end;
/

-- 함수 정보와 내용 확인
select * from user_objects where object_name = 'FN_TAX';
select * from user_source where name = 'FN_TAX';

-- 실행 1: execute
var v_tax number;
execute :v_tax := fn_tax(&eno);
print v_tax;


-- 실행 2: PL/SQL
-- 특정 사원에 대한 사번,세금

declare
    v_eno emp.eno%type;

begin
    
    dbms_output.put_line('--- 사번 입력: ---');
    v_eno := &eno;
    dbms_output.put_line(v_eno ||'사원에게 부가될 세금은'|| fn_tax(v_eno) || '입니다.');

end;

-- 실행 3: PL
-- 특정 사원에 대한 사번,사원명,연봉,세금
declare
    v_emp emp%rowtype;
    v_tax number(7,2);
    
begin
    dbms_output.put_line('--- 사번 입력: ---');
    v_emp.eno := &eno;
    
    select * into v_emp
    from emp
    where eno = v_emp.eno;
    dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| fn_tax(v_emp.eno));
exception
     when NO_DATA_FOUND then dbms_output.put_line(v_emp.eno || '번 사원은 존재하지 않습니다.');
end;
/

-- 모든 사원의 사번, 사원명 , 연봉, 세금
-- 커서와 반복문
declare
    v_emp emp%rowtype;
    v_tax number(7,2);
    -- 커서
    cursor c1 is select * from emp;
    v_cnt number;
begin
    -- basic loop
    /*
    open c1;
    loop
        fetch c1 into v_emp;
        exit when c1%notfound;
        dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| fn_tax(v_emp.eno));
    end loop;
        dbms_output.put_line('사원수:' || c1%rowcount);
    close c1;
    */
    /*
    -- while loop
    open c1;
    while c1%isopen loop
        fetch c1 into v_emp;
        exit when c1%notfound;
        if c1%found then
            dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| fn_tax(v_emp.eno));
        else c1%notfound;
            dbms_output.put_line('사원수:' || c1%rowcount);
        end if;
    end loop;
    close c1;
    */
    
    -- for loop
    for v_emp in c1 loop
    v_cnt := v_cnt + 1;
    dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.salary ||'|'|| fn_tax(v_emp.eno));
    end loop;
    dbms_output.put_line('사원수:' || v_cnt);
end;
/

-- 실행 3: SQL문에서 사용
-- 3-1. 특정 사원의 사번, 사원명, 연봉, 세금

select eno, ename, salary, fn_tax(eno) TAX
from emp
where eno = &eno;

-- 3-2. 전체 사원의 사번, 사원명, 연봉, 세금
select eno, ename, salary, fn_tax(eno) TAX
from emp
order by TAX desc, eno;

-- 3-3. 특정 업무에 해당하는 사원의 사번, 사원명, 연봉, 세금
select eno, ename, salary, fn_tax(eno) TAX
from emp
where job = upper('&job')
order by TAX desc, eno;

-- 프로시저, 함수 정리
select * from user_procedures;
select * from user_objects;

drop procedure P_JOB;
drop function FN_TAX;

































































































