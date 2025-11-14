set serveroutput on;

select * from emp;
select * from dept;

-- 문제7)FORD사원의 사번 사원명 업무 연봉 성과급 총연봉 부서번호 부서명
-- 부서명은 조인하여 구하시오.
-- 성과급은 null일때, 0으로 출력하시오.
-- 총연봉은 연봉과 성과급을 합하여 출력하시오
-- 데이터 위에 필드명을 출력하시오.
-- 변수의 사용은 3가지 방법으로 하시오

-- 1번: 스칼라 타입 변수
declare
    v_eno number(4);
    v_ename varchar2(10);
    v_job varchar2(9);
    v_salary number(7,2);
    v_commission number(7,2);
    v_sum number(7,2);
    v_dno number(2);
    v_dname varchar2(14);

begin
    select eno,ename,job,salary,nvl(commission,0),salary+nvl(commission,0),e.dno,dname
    into v_eno,v_ename,v_job,v_salary,v_commission,v_sum ,v_dno,v_dname
    from emp e inner join dept d
    on e.dno = d.dno
    where ename = 'FORD';
    dbms_output.put_line(v_eno||'|'||v_ename||'|'||v_job||'|'||v_salary||'|'||v_commission||'|'||v_sum||'|'||v_dno||'|'||v_dname);
end;
/

-- 2번: 레퍼런스 타입 변수 사용(type)

declare
    v_eno emp.eno%type;
    v_ename emp.ename%type;
    v_job emp.job%type;
    v_salary emp.salary%type;
    v_commission emp.commission%type;
    v_sum emp.salary%type;
    v_dno dept.dno%type;
    v_dname dept.dname%type;

begin
    select eno,ename,job,salary,nvl(commission,0),salary+nvl(commission,0),e.dno,dname
    into v_eno,v_ename,v_job,v_salary,v_commission,v_sum ,v_dno,v_dname
    from emp e inner join dept d
    on e.dno = d.dno
    where ename = 'FORD';
    dbms_output.put_line(v_eno||'|'||v_ename||'|'||v_job||'|'||v_salary||'|'||v_commission||'|'||v_sum||'|'||v_dno||'|'||v_dname);
end;
/




-- 3번: 레퍼런스 타입 변수 사용(row type)

declare
    v_emp emp%rowtype;
    v_dept dept%rowtype;
    v_sum number(7,2);
begin
    select eno,ename,job,salary,nvl(commission,0),salary+nvl(commission,0),e.dno,dname
    into v_emp.eno,v_emp.ename,v_emp.job,v_emp.salary,v_emp.commission,v_sum ,v_dept.dno,v_dept.dname
    from emp e inner join dept d
    on e.dno = d.dno
    where ename = 'FORD';
    dbms_output.put_line(v_emp.eno||'|'||v_emp.ename||'|'||v_emp.job||'|'||v_emp.salary||'|'||v_emp.commission||'|'||v_sum||'|'||v_dept.dno||'|'||v_dept.dname);
end;
/
/*
-- if문 사용
-- 성과급의 null 처리, 부서번호에 대한 부서명 처리(조인을 사용하지 않음)
-- 총연봉 계산

declare
    v_emp emp%rowtype;
    v_dname varchar2(14);
    v_sum number(7,2);
begin
    select eno,ename,job,salary,commission,dno
    into v_emp.eno,v_emp.ename,v_emp.job,v_emp.salary,v_emp.commission,v_emp.dno
    from emp
    where ename = 'FORD';
    
    -- 성과급에 대한 null처리
    if v_emp.commission is null then 
        v_emp.commission := 0;
    end if;
    
    -- 총연봉 계산
    v_sum := v.emp.salary + v_emp.commission;
    
    -- 부서명 처리
    if v_emp.dno = 10 then
       v_dname := 'ACCOUNTING';
    elsif v_emp.dno = 20 then
       v_dname := 'RESEARCH';
    elsif v_emp.dno = 30 then
      v_dname := 'SALES';
    elsif v_emp.dno = 40 then
       v_dname := 'OPERATIONS';
    end if;   
    
    dbms_output.put_line(v_emp.eno||'|'||v_emp.ename||'|'||v_emp.job||'|'||v_emp.salary||'|'||v_emp.commission||'|'||v_sum||'|'||dno);
end;
/
*/

-- case문 사용
-- 성과급의 null 처리, 부서번호에 대한 부서명 처리(조인을 사용하지 않음)
-- 총연봉 계산

declare
    v_emp emp%rowtype;
    v_dname varchar2(14);
    v_sum number(7,2);
begin
    select eno,ename,job,salary,commission,dno
    into v_emp.eno,v_emp.ename,v_emp.job,v_emp.salary,v_emp.commission,v_emp.dno
    from emp
    where ename = 'FORD';
    
    -- 성과급에 대한 null처리
    if v_emp.commission is null then 
        v_emp.commission := 0;
    end if;
    
    -- 총연봉 계산
    v_sum := v.emp.salary + v_emp.commission;
    
    -- 부서명 처리(case문 사용)
    case 
        when v_emp.dno = 10 then v_dname := 'ACCOUNTING';
        when v_emp.dno = 20 then v_dname := 'RESEARCH';
        when v_emp.dno = 30 then v_dname := 'SALES';
        when v_emp.dno = 40 then v_dname := 'OPERATIONS';
    end case;
    
    /*
    -- 부서명 처리2-2(case문 사용)
    case v_emp.dno
        when 10 then v_dname := 'ACCOUNTING';
        when 20 then v_dname := 'RESEARCH';
        when 30 then v_dname := 'SALES';
        when 40 then v_dname := 'OPERATIONS';
    end case;
    */
    dbms_output.put_line(v_emp.eno||'|'||v_emp.ename||'|'||v_emp.job||'|'||v_emp.salary||'|'||v_emp.commission||'|'||v_sum||'|'||v_emp.dno||'|'||v_dname);
end;
/

-- 문제8) 사번이 7654인 사원의 사번, 사원명, 연봉, 성과급, 총연봉, 연봉등급, 지역명, 부서번호, 부서명, 지역명을 출력하시오.
-- 조인을 사용하지 않음.
-- 성과급이 null일 때 처리
-- 총연봉은 연봉과 성과급을 더하여 계산함.
-- 5000이상 5등급, 3000이상5000 4등급, 2000이상 3000미만 3등급,1000이상 2000미만 2등급, 1000미만 1등급
-- 부서명과 지역명은 dept 테이블을 참고
-- if문과 case문의 2가지 방법으로 연봉등급,부서명,지역명을 처리하시오.
-- 3가지 변수 선언 방식을 사용하여 문제를 해결하시오.

declare
    v_eno number(4);
    v_ename varchar(14);
    v_salary number(7,2);
    v_commission number(7,2);
    v_sum number(7,2);
    v_salgrade varchar2(12);
    v_loc varchar2(13);
    v_dname varchar2(14);
    v_dno number(2);
    
begin
    select eno,ename,salary,nvl(commission,0),dno 
    into v_eno,v_ename,v_salary,v_commission,v_dno
    from emp
    where eno = 7654;
   
    
    -- 성과급
    if v_commission is null then
       v_commission := 0;
    end if;
    
    --  총연봉
    v_sum := v_commission + v_salary;
    
    /*
    if v_salary >= 5000 then
        v_salgrade := '5등급';
    elsif v_salary >= 3000 then
        v_salgrade := '4등급';
    elsif v_salary >= 2000 then
        v_salgrade := '3등급';    
    elsif v_salary >= 1000 then
        v_salgrade := '2등급'; 
    else
        v_salgrade := '1등급';    
    end if;
    
    if v_dno = 10 then
        v_dname := 'ACCOUNTING';
        v_loc := 'NEW YORK';
    elsif v_dno = 20 then
        v_dname := 'RESEARCH';
        v_loc := 'DALLAS';
    elsif v_dno = 30 then
        v_dname := 'SALES';
        v_loc := 'CHICAGO';
    elsif v_dno = 40 then
        v_dname := 'OPERATIONS';
        v_loc := 'OPERATIONS';
    end if;
    */
    
    case
        when v_salary >= 5000 then v_salgrade := '5등급';
        when v_salary >= 3000 then v_salgrade := '4등급';
        when v_salary >= 2000 then v_salgrade := '3등급';
        when v_salary >= 1000 then v_salgrade := '2등급';
        else v_salgrade := '1등급'; 
    end case;
    
    case
        when v_dno = 10 then
            v_dname := 'ACCOUNTING';
            v_loc := 'NEW YORK';
        when v_dno = 20 then
            v_dname := 'RESEARCH';
            v_loc := 'DALLAS';
        when v_dno = 30 then
            v_dname := 'SALES';
            v_loc := 'CHICAGO';
        when v_dno = 40 then
            v_dname := 'OPERATIONS';
            v_loc := 'BOSTON';  
        end case;    

    dbms_output.put_line(v_eno ||'|'||v_ename||'|'||v_salary||'|'||v_commission||'|'||v_sum||'|'||v_salgrade||'|'||v_loc||'|'||v_dname||'|'||v_dno);
end;
/

-- 레퍼런스 타입 변수 (type)
declare
    v_eno emp.eno%type;
    v_ename emp.ename%type;
    v_salary emp.salary%type;
    v_commission emp.commission%type;
    v_sum number(7,2);
    v_salgrade varchar2(12);
    v_loc varchar2(13);
    v_dname varchar2(14);
    v_dno emp.dno%type;
    
begin
    select eno,ename,salary,nvl(commission,0),dno 
    into v_eno,v_ename,v_salary,v_commission,v_dno
    from emp
    where eno = 7654;
   
    
    -- 성과급
    if v_commission is null then
       v_commission := 0;
    end if;
    
    --  총연봉
    v_sum := v_commission + v_salary;
    
    /*
    if v_salary >= 5000 then
        v_salgrade := '5등급';
    elsif v_salary >= 3000 then
        v_salgrade := '4등급';
    elsif v_salary >= 2000 then
        v_salgrade := '3등급';    
    elsif v_salary >= 1000 then
        v_salgrade := '2등급'; 
    else
        v_salgrade := '1등급';    
    end if;
    
    if v_dno = 10 then
        v_dname := 'ACCOUNTING';
        v_loc := 'NEW YORK';
    elsif v_dno = 20 then
        v_dname := 'RESEARCH';
        v_loc := 'DALLAS';
    elsif v_dno = 30 then
        v_dname := 'SALES';
        v_loc := 'CHICAGO';
    elsif v_dno = 40 then
        v_dname := 'OPERATIONS';
        v_loc := 'OPERATIONS';
    end if;
    */
    
    case
        when v_salary >= 5000 then v_salgrade := '5등급';
        when v_salary >= 3000 then v_salgrade := '4등급';
        when v_salary >= 2000 then v_salgrade := '3등급';
        when v_salary >= 1000 then v_salgrade := '2등급';
        else v_salgrade := '1등급'; 
    end case;
    
    case
        when v_dno = 10 then
            v_dname := 'ACCOUNTING';
            v_loc := 'NEW YORK';
        when v_dno = 20 then
            v_dname := 'RESEARCH';
            v_loc := 'DALLAS';
        when v_dno = 30 then
            v_dname := 'SALES';
            v_loc := 'CHICAGO';
        when v_dno = 40 then
            v_dname := 'OPERATIONS';
            v_loc := 'BOSTON';  
        end case;    

    dbms_output.put_line(v_eno ||'|'||v_ename||'|'||v_salary||'|'||v_commission||'|'||v_sum||'|'||v_salgrade||'|'||v_loc||'|'||v_dname||'|'||v_dno);
end;
/




-- 레퍼런스 타입 변수 (rowtype)
declare
    v_emp emp%rowtype;
    v_dept dept%rowtype;
    v_sum number(7,2);
    v_salgrade varchar2(14);
    v_dname varchar2(13);
    v_loc varchar(14);

begin
    select eno,ename,salary,nvl(commission,0),dno 
    into v_emp.eno,v_emp.ename,v_emp.salary,v_emp.commission,v_emp.dno
    from emp
    where eno = 7654;
   
    
    -- 성과급
    if v_emp.commission is null then
       v_emp.commission := 0;
    end if;
    
    --  총연봉
    v_sum := v_emp.commission + v_emp.salary;
    
    /*
    if v_salary >= 5000 then
        v_salgrade := '5등급';
    elsif v_salary >= 3000 then
        v_salgrade := '4등급';
    elsif v_salary >= 2000 then
        v_salgrade := '3등급';    
    elsif v_salary >= 1000 then
        v_salgrade := '2등급'; 
    else
        v_salgrade := '1등급';    
    end if;
    
    if v_dno = 10 then
        v_dname := 'ACCOUNTING';
        v_loc := 'NEW YORK';
    elsif v_dno = 20 then
        v_dname := 'RESEARCH';
        v_loc := 'DALLAS';
    elsif v_dno = 30 then
        v_dname := 'SALES';
        v_loc := 'CHICAGO';
    elsif v_dno = 40 then
        v_dname := 'OPERATIONS';
        v_loc := 'OPERATIONS';
    end if;
    */
    
    case
        when v_emp.salary >= 5000 then v_salgrade := '5등급';
        when v_emp.salary >= 3000 then v_salgrade := '4등급';
        when v_emp.salary >= 2000 then v_salgrade := '3등급';
        when v_emp.salary >= 1000 then v_salgrade := '2등급';
        else v_emp.salgrade := '1등급'; 
    end case;
    
    case
        when v_emp.dno = 10 then
            v_dept.dname := 'ACCOUNTING';
            v_dept.loc := 'NEW YORK';
        when v_emp.dno = 20 then
            v_dept.dname := 'RESEARCH';
            v_dept.loc := 'DALLAS';
        when v_emp.dno = 30 then
            v_dept.dname := 'SALES';
            v_dept.loc := 'CHICAGO';
        when v_emp.dno = 40 then
            v_dept.dname := 'OPERATIONS';
            v_dept.loc := 'BOSTON';  
        end case;    

    dbms_output.put_line(v_emp.eno ||'|'||v_emp.ename||'|'||v_emp.salary||'|'||v_emp.commission||'|'||v_sum||'|'||v_salgrade||'|'||v_loc||'|'||v_dname||'|'||v_emp.dno);
end;
/

-- 문제9) 정수를 입력하여 그 수가 양수인지 음수인지 0인지를 판별하시오.
-- 입력 메시지 생성하고, 입력을 받도록 하는 방법
-- accept input prompt '정수를 입력하시오';

/*
declare
    v_num number(10);
    v_result varchar2(10);
begin
    -- 콘솔로부터 입력받는 방법 (oracle에서만 가능)
    v_num := &input;

    if v_num > 0 then v_result := '양수';
    elsif v_num < 0 then v_result := '음수';
    else v_result := '0';
    end if;
    
    dbms_output.put_line(v_num || '은' || v_result || '입니다.');
end;
/
*/

-- 문제10) 사원번호를 입력하여, 사원에 대한 사번, 사원명, 업무, 연봉을 출력하시오.
/*
accept eno prompt '사번을 입력하세요';
declare
    v_emp emp%rowtype;

begin
    select * into v_emp
    from emp
    where eno = &eno;
    
    dbms_output.put_line(v_emp.eno ||'|'|| v_emp.ename ||'|'|| v_emp.job ||'|'|| v_emp.salary);
end;
/
*/
-- 문제11) 정수를 입력하여 짝수인지, 홀수인지를 판별하시오.
-- accept input prompt '정수를 입력하세요';
set serveroutput on;
declare 
    v_num number(10);
    v_result varchar2(14);
    
begin
    v_num := &input_number;
    
    if mod(v_num,2) = 0 then 
        v_result := '짝수';
    else 
        v_result := '홀수';
    end if;
    
    dbms_output.put_line(v_num || '은' || v_result || '입니다.');
end;
/

-- 문제11) 정수를 입력하여, 입력한 수가 3의 배수인지, 4의 배수인지, 3과4의 공배수인지, 3과4의 공배수도 아닌지를 판별하시오.
declare
    v_num number(10);
    v_result varchar2(14);
begin
    v_num := &input_number;
    if mod(v_num,3) = 0 then
        dbms_output.put_line(v_num || '은3의 배수입니다.');
    elsif mod(v_num,4) = 0 then
        dbms_output.put_line(v_num || '은4의 배수입니다.'); 
    elsif mod(v_num,3) = 0 and (v_num,4) = 0 then
        dbms_output.put_line(v_num || '은3과4의 배수입니다.'); 
    else 
        dbms_output.put_line(v_num || '은3과4의 배수가 아닙니다.'); 
    end if;
end;
/
    

-- 문제12) 국어, 영어, 수학 점수를 입력하여 총점 평균 학점을 구하시오
-- 변수명: v_kor, v_eng, v_mat, v_tot, v_avg, v_grd
-- 학점은 평균이 90점 이상이면 A, 80점 이상이면 B, 70점 이상이면 C, 60점 이상이면 D, 60점 미만이면 F를 저장하시오.
-- 평균은 소숫점 2째자리로 반올림하시오.
-- 학점 계산은 2가지의 조건문을 사용하시오.

declare
    v_kor number(4);
    v_eng number(4);
    v_mat number(4);
    v_tot number(7,2);
    v_avg number(7,2);
    v_grd varchar2(14);
    
begin 
    v_kor := &input_kor;
    v_eng := &input_eng;
    v_mat := &input_mat;
    
    v_tot := v_kor + v_eng + v_mat;
    v_avg := v_tot / 3;
    
    if v_avg >= 90 then 
        v_grd := 'A';
    elsif v_avg >= 80 then 
        v_grd := 'B';
    elsif v_avg >= 70 then 
        v_grd := 'C';
    elsif v_avg >= 60 then 
        v_grd := 'D';
    else 
        v_grd := 'F';
    end if;
    
    /*
    case
    when v_avg >= 90 then v_grd := 'A';
    when v_avg >= 80 then v_grd := 'B';
    when v_avg >= 70 then v_grd := 'C';
    when v_avg >= 60 then v_grd := 'D';
    else  v_grd := 'F';
     
    end case;
    */
    
    case trunc(v_avg/10) -- -> switch ~ case문 확용
        when 10 then v_grd := 'A';
        when 9 then v_grd := 'A';
        when 8 then v_grd := 'B';
        when 7 then v_grd := 'C';
        when 6 then v_grd := 'D';
        else v_grd := 'F';
    end case;    
    
    dbms_output.put_line('총점:' || v_tot || '평균:' || v_avg || '학점:' || v_grd); 
end;
/

-- 문제13) 사원명을 입력하여, 사원의 사번, 사원명, 연봉, 성과급, 총연봉, 인상된 총연봉을 출력하시오.
-- 성과급이 null일 때의 처리를 하시오.
-- 총연봉은 연봉과 총연봉을 더하여 계산하시오.
-- 인상된 총연봉은 총연봉의 10%를 더하여 계산하시오
-- 인상된 총연봉은 소수점 둘째자리로 반올림하여 출력하시오.
-- 3가지의 변수를 사용하시오.

-- 스칼렛 타입

declare
    v_eno number(4);
    v_ename varchar2(10);
    v_salary number(7,2);
    v_commission number(7,2);
    v_sum number(7,2);
    v_addsum number(7,2);
    
begin
    -- v_ename := &input_ename;
    select eno,ename,salary,commission
    into v_eno,v_ename,v_salary,v_commission
    from emp 
    where ename = &input_ename;
    
    -- 성과급에 대한 null처리
    if v_commission is null then 
        v_commission := 0;
    end if;
    
    -- 총연봉 계산
    v_sum := v_commission + v_salary;
    v_addsum := v_sum / 10 + v_sum;
    
    dbms_output.put_line(v_eno || '|' || v_ename || '|' || v_salary || '|' || v_commission || '|' || v_sum || '|' || v_addsum);

end;
/

-- 레퍼런스 타입(type)

declare
    v_eno emp.eno%type;
    v_ename emp.ename%type;
    v_salary emp.salary%type;
    v_commission emp.commission%type;
    v_sum number(7,2);
    v_addsum number(7,2);
    
begin
    -- v_ename := &input_ename;
    select eno,ename,salary,commission
    into v_eno,v_ename,v_salary,v_commission
    from emp 
    where ename = &input_ename;
    
    -- 성과급에 대한 null처리
    if v_commission is null then 
        v_commission := 0;
    end if;
    
    -- 총연봉 계산
    v_sum := v_commission + v_salary;
    v_addsum := v_sum / 10 + v_sum;
    
    dbms_output.put_line(v_eno || '|' || v_ename || '|' || v_salary || '|' || v_commission || '|' || v_sum || '|' || v_addsum);

end;
/

-- 레퍼런스 타입(rowtype)

declare
    v_emp emp%rowtype;
    
begin
    select eno,ename,salary,commission
    into v_emp.eno,v_emp.ename,v_emp.salary,v_emp.commission
    from emp 
    where ename = '&ename';
    
    -- 성과급에 대한 null처리
    if v_emp.commission is null then 
        v_emp.commission := 0;
    end if;
    
    -- 총연봉 계산
    v_sum := v_emp.commission + v_emp.salary;
    v_addsum := v_sum / 10 + v_sum;
    
    dbms_output.put_line(v_emp.eno || '|' || v_emp.ename || '|' || v_emp.salary || '|' || v_emp.commission || '|' || v_sum || '|' || v_addsum);

end;
/



-- 문제1) 1부터 10까지 1씩 증가하는 값을 출력하시오.
-- 1. 기본 loop문
declare
    v_num number := 1; -- 초기값
begin
    loop
        dbms_output.put_line(v_num);
        v_num := v_num +1; -- 증강값
        -- if v_num > 10 then exit; -- 탈출 조건 1
        -- end if;
        exit when v_num > 10; -- 탈출 조건 2
    end loop;
end;
/

-- 2. while문
declare
    v_num number := 1;
begin
    while v_num < 10 loop
        v_num := v_num + 1;
        dbms_output.put_line(v_num);
    end loop;
end;
/

-- 3. for문
begin
    for i in 1..5 loop
        dbms_output.put_line(i);
    end loop;

end;
/

-- 문제2) 입력한 정수까지 중에서 3의 배수를 출력하고, 합계와 개수를 출력하시오.
-- 변수명: i(제어변수), v_num: 입력한 정수, v_tot(합계), v_cnt(개수)
-- 3가지 반복문으로 처리하시오.

-- 1번 기본 loop문
declare
    i number := 1;  -- 초기값
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
    loop
        if mod(i,3) = 0 then 
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
        end if;
         i := i + 1; -- 증감값
        exit when i > v_num; -- 탈출조건
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/

-- 2번 while문
declare
    i number := 1;  -- 초기값
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
    while i <= v_num loop
        if mod(i,3) = 0 then 
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
        end if;
         i := i + 1; -- 증감값
        exit when i > v_num; -- 탈출조건
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/

-- 3번 for문
declare
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
    for i  in 1..v_num loop
        if mod(i,3) = 0 then 
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
        end if;
         i := i + 1; -- 증감값
        exit when i > v_num; -- 탈출조건
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/

-- 문제2)
declare
    i number := 1;  -- 초기값
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
    loop
        if mod(i,3) = 0 and mod(i,4) = 0 then 
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
        end if;
         i := i + 1; -- 증감값
        exit when i > v_num; -- 탈출조건
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/

-- 문제3)

declare
    i number := 0;  -- 초기값
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
    
    loop
        i := i + 1; -- 증감값
        exit when i > v_num; -- 탈출조건
        
        if mod(i,3) = 0 then 
            continue;
        end if;
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/

 -- while
declare
    i number := 0;  -- 초기값
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
        while i < v_num loop
        i := i + 1; -- 증감값
        
        if mod(i,3) = 0 then 
            continue;
        end if;
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
         
        exit when i > v_num; -- 탈출조건
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/

 -- forin
declare
    i number := 0;  -- 초기값
    v_num number;
    v_tot number := 0;
    v_cnt number := 0;

begin
    v_num := &input;
        for i in 1 .. v_num loop
        
        if mod(i,3) = 0 then 
            continue;
        end if;
        
            dbms_output.put(i || ' ');
            v_tot := v_tot + i;
            v_cnt := v_cnt + 1;
         
        exit when i > v_num; -- 탈출조건
    end loop;
    dbms_output.put_line('');
    dbms_output.put_line('합계:'||v_tot);
    dbms_output.put_line('갯수:'||v_cnt);
end;
/



-- 문제14) dept 테이블의 모든 정보를 출력하시오.
-- ORA-01422: exact fetch returns more than requested number of rows
-- 여러 개의 행을 가져오려면 반복문과 커서를 사용해야 함.

declare
    v_dept dept%rowtype;
begin
    select * into v_dept
    from dept;
    
    dbms_output.put_line(v_dept.dno || '|' || v_dept.dname || '|' || v_dept.loc);
end;
/

-- 1번 방법: basic loop와 커서의 사용
declare
    v_dept dept%rowtype;
    -- 커서의 선언
    cursor c1 is select * from dept;
begin
    open c1; -- 커서 열기
    
    loop
        fetch c1 into v_dept.dno, v_dept.dname, v_dept.loc;
        exit when c1%notfound; -- 탈출 조건 -> c1으로 더 이상의 데이터가 없다면
        dbms_output.put_line(v_dept.dno || '|' || v_dept.dname || '|' || v_dept.loc);
    end loop;
    
    close c1; -- 커서 닫기
end;
/

-- 2번 방법: while loop와 커서의 사용
declare
    v_dept dept%rowtype;
    -- 커서의 선언
    cursor c1 is select * from dept;
begin
    open c1; -- 커서 열기
    
    while c1%isopen loop
        fetch c1 into v_dept.dno, v_dept.dname, v_dept.loc;
        
        if c1%found then
            dbms_output.put_line(v_dept.dno || '|' || v_dept.dname || '|' || v_dept.loc);
        elsif c1%notfound then
            close c1;
        end if;
    end loop;
    
    -- close c1; -- 커서 닫기
end;
/

-- 3번 방법: for loop와 커서의 사용

declare
    v_dept dept%rowtype;
    -- 커서의 선언
    cursor c1 is select * from dept;
begin
    -- open c1; -- 커서 열기 (for loop는 자동으로 커서를 열고 닫는다.)
    
    for v_dept in c1 loop
        -- fetch문도 사용하지 않음 for loop에서 커서에 대한 정보를 v_dept에 가지고 있기 때문..
        -- fetch c1 into v_dept.dno, v_dept.dname, v_dept.loc;
        dbms_output.put_line(v_dept.dno || '|' || v_dept.dname || '|' || v_dept.loc);
    end loop;
    
    -- close c1; -- 커서 닫기
end;
/















































































































































































































