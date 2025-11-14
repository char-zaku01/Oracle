
create table emp as select * from employee;
create table dept as select * from department;

-- < 제약조건의 활성화와 비활성화 >

-- 데이터 추가
-- check 제약조건의 위배되는 값을 추가하기 때문에 에러발생
insert into emp(eno, ename, job, salary, dno) values(8000, 'KIM', 'MANAGER', 6000, 10);

-- emp.salary의 check 제약조건을 비활성화
alter table emp
disable constraint emp_salary_c;

-- emp.salary의 check 제약조건을 활성화
-- ORA-02293: cannot validate (HM01.EMP_SALARY_C) - check constraint violated
-- 이미 존재하는 값이 check 제약조건에 위배되는 값이기 때문에 에러발생
alter table emp
enable constraint emp_salary_c;

-- 데이터 삭제 - check 제약조건에 위배되는 값을 제거
delete from emp where not salary between 800 and 5000;
commit;

select * from emp;
-- check 제약조건 활성화
alter table emp
enable constraint emp_salary_c;

-- ###########################################################################
-- 데이터 추가
-- ORA-02291: integrity constraint (HM01.EMP_DNO_FK) violated - parent key not found
-- dept 테이블에는 50번부서의 정보가 없기 때문에 발생하는 에러
insert into emp(eno, ename, job, salary, dno) values(8000, 'KIM', 'MANAGER', 4000, 50);

-- emp.dno의 foreign key 제약조건을 비활성화 
alter table emp
disable constraint emp_dno_fk;

-- 데이터 추가
insert into emp(eno, ename, job, salary, dno) values(8000, 'KIM', 'MANAGER', 4000, 50);
commit;
select * from emp;

-- emp.dno의 foreign key 제약조건을 활성화
-- ORA-02298: cannot validate (HM01.EMP_DNO_FK) - parent keys not found
alter table emp
enable constraint emp_dno_fk;

-- 방법1: emp.dno가 dept.dno에 없는 데이터를 삭제


-- 방법2: dept.dno에 50번 부서를 추가
insert into dept values(50, 'MAKETING', 'SEOUL');
commit;
select * from dept;

-- emp.dno의 foreign key 제약조건을 비활성화
alter table emp
enable constraint emp_dno_fk;

-- #############################################################################
-- < 테이블의 구조를 변경할 때 발생하는 문제 >
-- 1. 컬럼을 삭제할 때 발생하는 문제(참조 무결성이 설정되어 있는 부모 테이블의 기본키를 삭제할 때)
-- ORA-12992: cannot drop parent key column
alter table dept drop column dno;

-- 제약조건이 없어 문제가 발생하지 않음
alter table emp drop column manager;
desc emp;
select * from emp;

-- 2. 컬럼명을 변경할 때 발생하는 문제
alter table dept rename column dno to deptno;
desc dept;

-- 2. 컬럼의 크기를 줄일 때 발생하는 문제
-- ORA-01441: cannot decrease column length because some value is too big
-- 이미 존재하는 값의 크기가 줄이고자 하는 값의 크기보다 크기 때문에 줄일 수 없다.
alter table emp modify ename varchar2(5);

-- 3. 컬럼의 타입을 변경할 때 발생하는 문제
-- ORA-01439: column to be modified must be empty to change datatype
-- 존재하는 데이터의 타입과 다르므로 변경 불가
alter table emp modify ename number(12);

select * from user_constraints where table_name in ('DEPT','EMP');
select * from user_tab_columns where table_name in ('EPM');

-- ###########################################################################
-- [ 뷰(view) ]
select * from user_tables;
drop table emp;
drop table dept;

create table emp as select * from employee;
create table dept as select * from department;

select * from emp;
select * from dept;

-- 1. 단순 뷰 -> 테이블의 컬럼 전체
create view v_emp1 as select * from emp;

select * from v_emp1;
desc v_emp1;

-- 2. 단순 뷰 -> 테이블의 특정 컬럼
create view v_emp2 as select eno,ename,job,dno from emp;

select * from v_emp2;
desc v_emp2;

-- 3. 단순 뷰 -> 테이블의 특정 컬럼을 컬럼명을 변경하여 생성
create view v_emp3(사번, 사원명, 업무, 부서번호) as select eno, ename, job, dno from emp;

select * from v_emp3;
desc v_emp3;

-- 4-1. 단순 뷰 -> 테이블의 컬럼을 활용한 수식을 사용한 뷰를 생성
create view v_emp4(사번, 사원명, 연봉, 성과급, 총연봉) 
as select eno, ename, salary, nvl(commission,0), salary+nvl(commission,0) from emp;


-- 4-2. 단순 뷰 -> 테이블의 컬럼을 활용한 수식을 사용한 뷰를 생성
create view v_emp5 
as select eno 사번, ename 사원명, salary 연봉, nvl(commission,0) 성과급, salary+nvl(commission,0) 총연봉 from emp;

-- 5. 단순 뷰 -> 테이블의 특정 컬럼과 특정 행에 대한 뷰를 생성
create view v_emp6
as select eno, ename, job, manager, hiredate, dno from emp where dno = 30;

-- 6. 복합 뷰 -> 2개 이상의 테이블을 조인하여 생성한 뷰
create view v_com1(사번,사원명,업무,부서번호,부서명)
as select eno, ename, job, e.dno, dname from emp e, dept d where e.dno = d.dno;

-- 7. 복합 뷰 -> 2개 이상의 테이블을 조인하여 생성한 뷰
create view v_com2(사번,사원명,업무,부서번호,부서명,연봉,성과급,총연봉)
as select eno, ename, job, dno, dname, salary, nvl(commission,0), salary+nvl(commission,0)
from emp natural join dept;

-- 뷰 삭제
drop view v_emp5;

select * from v_com2;
desc v_com2;

-- 뷰 데이터 사전 확인
select * from user_views;

drop view v_emp1;
-- v_emp1 생성
create view v_emp1 as select eno , ename , job , dno
from emp where job = 'SALESMAN';

-- v_emp1 확인
desc v_emp1;
select * from V_emp1;

-- v_emp1 부서번호 40번으로 변경
update v_emp1 set dno = 40 where job = 'SALESMAN';

-- v_emp1 데이터 추가
-- 문제점: 뷰를 통해서 원본 테이블에 데이터가 추가되고 있다.
insert into v_emp1 values(9000, '김길동', 'SALESMAN', 30);

-- v_emp1 데이터 삭제
-- 문제점 : 뷰를 통해서 원본 테이블의 데이터가 삭제됨.
delete from v_emp1 where ename = 'ALLEN';

/*
< 뷰의 문제점과 해결책 >
-- 뷰의 목적과 정확하게 부합함.
1. 문제점: 보안을 위해서 특정열과 특정행에 대한 정보만 확인할 수 있도록 뷰를 생성하였지만,
추가, 수정, 삭제 작업을 통해서 원본 데이터의 값을 변경하고 있다.
2. 해결책: 뷰를 생성할 때, 뷰를 통해서는 데이터의 추가,수정,삭제 작업을 할 수 없도록 설정한다.
*/

rollback;
select * from emp;
drop table emp;
create table emp as select * from employee;

-- 문제1) emp테이블로부터 사번, 사원명, 업무, 부서번호 컬럼을 조회하고, 업무가 SALESMAN인 사원을 조회하는 뷰 v_emp1을 생성하시오.
-- 뷰를 통해서는 읽기만 가능하고, 추가/삭제/수정은 불가하도록 설정하시오.
create or replace view v_emp1
as select eno, ename, job, dno from emp where job = 'SALESMAN' with read only;

desc v_emp1;
select * from v_emp1;

-- read only 컬럼이 y로 변경된 것을 확인해야 함.

-- 검증 : 추가
insert into v_emp1 values(9000,'김길동','SALESMAN',30);

-- 검증 : 수정
update v_emp1 set dno = 40 where job = 'SALESMAN';

-- 검증 : 삭제
delete from v_emp1 where eno = 9000;

/*
< 뷰의 문제점2와 해결책2 >
1. 문제점2: 업무가 MANAGER인 사원의 정보를 확인하는 뷰라면, 업무가 MANAGER인 사원의 데이터는 추가,수정,삭제가 가능하도록 하고 이외의 업무는 추가, 수정, 삭제가 불가하도록 설정해야 한다.
2. 해결책2: 뷰의 조건에 대해서만 추가, 수정, 삭제가 가능한 뷰로 설정
*/

-- 뷰의 생성 (일반)
create or replace view v_emp2
as select eno, ename, job, dno from emp where job = 'MANAGER';

-- 추가 -> 성공 -> 문제점: MANAGER가 아닌 사원은 추가가 불가하도록 설정해야 함.
insert into v_emp2 values(9000, 'KIM', 'ANALYST', 40);
select * from v_emp2;
select * from emp;

-- 수정 -> 조건에 부합하지 않기 때문에 실행된 행이 없음
update v_emp2 set dno = 40 where job = 'SALESMAN';
select * from v_emp2;
select * from emp;

-- 수정 -> 조건에 부합하기 때문에 변경이 됨.
update v_emp2 set dno = 40 where job = 'MANAGER';
select * from v_emp2;
select * from emp;

-- 삭제 -> 조건에 부합하지 않기 때문에 실행된 행이 없음
delete from v_emp2 where job = 'SALESMAN';
select * from v_emp2;
select * from emp;

-- 삭제 -> 조건에 부합하기 때문에 삭제가 됨.
delete from v_emp2 where job = 'MANAGER';
select * from v_emp2;
select * from emp;

-- 뷰의 생성(조건에 부합하는 데이터만 추가,수정,삭제가 가능)
rollback;
create or replace view v_emp3
as select eno, ename, job, dno from emp where job = 'MANAGER' with check option;

desc v_emp3;
select * from v_emp3;
select * from user_views;

-- 데이터 추가: 검증1 -> 업무가 MANAGER가 아닌 사원 -> 실패
-- ORA-01402: view WITH CHECK OPTION where-clause violation
insert into v_emp3 values(9000,'KIM','ANALYST',40);
select * from v_emp3;
select * from user_views;

-- 데이터 추가: 검증2 -> 업무가 MANAGER인 사원 -> 성공
insert into v_emp3 values(9000,'KIM','MANAGER',40);
select * from v_emp3;
select * from emp;

-- 데이터 수정: 검증1 -> 업무가 MANAGER가 아닌 사원
-- 0개 행 이(가) 업데이트되었습니다.
update v_emp3 set dno = 40 where job = 'ANALYST';
select * from v_emp3;
select * from emp;

-- 데이터 수정: 검증2 -> 업무가 MANAGER인 사원
update v_emp3 set dno = 40 where job = 'MANAGER';
select * from v_emp3;
select * from emp;

-- 데이터 삭제: 검증1 -> 업무가 MANAGER가 아닌 사원
-- 0개 행 이(가) 삭제되었습니다.
delete from v_emp3 where job = 'ANALYST';
select * from v_emp3;
select * from emp;

-- 데이터 삭제: 검증2 -> 업무가 MANAGER인 사원
-- 4개 행 이(가) 삭제되었습니다.
delete from v_emp3 where job = 'MANAGER';
select * from v_emp3;
select * from emp;


select * from user_views;
drop view v_emp3;

-- < 뷰를 생성하고, 사용할 때의 문제점 >
-- 1. 뷰에 함수를 사용한 가상컬럼이 있는 경우 -> 데이터의 추가가 불가하다.
create or replace view v_emp1(사번,사원명,연봉,성과급,총연봉)
as select eno, ename, salary, nvl(commission,0), salary+nvl(commission,0) from emp;

desc v_emp1;

-- 뷰의 가상컬럼을 통해서 값을 추가하거나 변경할 수 없다.
-- SQL 오류: ORA-01733: virtual column not allowed here
insert into v_emp1 values(9000,'KIM',3000,500,5000);

-- 2. 그룹함수를 사용한 가상컬럼이 있는 경우
create or replace view v_emp2(부서번호, 총연봉, 평균연봉)
as select dno, sum(salary), trunc(avg(salary),2) from emp group by dno order by dno;

desc v_emp2;
select * from v_emp2;

-- ORA-01733: virtual column not allowed here
-- 그룹함수를 통한 가상컬럼이 있는 경우 값의 추가나 변경이 불가함.
insert into v_emp2 values(40, 8500, 2150);

drop view v_emp2;
select * from user_views;

drop view v_hiredate;
-- hiredate 뷰 생성

create or replace view v_hiredate
as select eno, ename, hiredate, salary from emp where substr(hiredate,1,2) = '81' with check option;
desc emp;
desc v_hiredate;
select * from emp;
select * from user_views;
select * from v_hiredate;

-- 추가
-- ORA-01402: view WITH CHECK OPTION where-clause violation
insert into v_hiredate values(9000, 'DEREK', '82/01/01', 3000);
select * from user_views;
select * from v_hiredate;
-- 추가
-- 1981년인 데이터
insert into v_hiredate values(9000, 'DEREK', '81/02/01', 3000);
select * from user_views;
select * from v_hiredate;
-- 수정
-- 1981년이 아닌 데이터
-- ORA-01402: view WITH CHECK OPTION where-clause violation
update v_hiredate set hiredate = '82/12/31' where hiredate = '81/02/01';

-- 수정
-- 1981년인 데이터
update v_hiredate set substr(hiredate,1,2) = 84 where ename = 'DEREK';

-- 1981년인 데이터
update v_hiredate set hiredate = '82/12/31'; 


-- 삭제
delete from v_hiredate where hiredate = '81/01/01';

truncate table emp;
insert into emp select * from employee;
-- ##########################################################################
-- 인라인 뷰, rownum 
-- 문제1) emp 테이블에 일련번호를 생성하시오.
select rownum, e. * from emp e;

-- 문제2) 연봉을 기준으로 내림차순을 하고, 일련번호를 생성하시오
-- 문제점: 일련번호도 정렬됨
select rownum, e.* from emp e order by salary desc;

-- 해결책: 인라인뷰를 사용해서 정렬한 후에 rownum에 반영함
select rownum, e.* from (select * from emp order by salary desc) e;

-- 문제3) 연봉을 기준으로 내림차순하여, 상위 3건만 출력하시오.
-- 실무에서 아주 많이 사용하는 방법
-- 상품 건수, 게시글 건수
-- 단점: 가독성이 떨어진다.
select rownum, e.* from (select * from emp order by salary desc) e where rownum <=3; 

-- 해결: with절을 사용
with e as (select * from emp order by salary desc)
select rownum, e.* from e where rownum <=3;


-- ###########################################################################
-- 시퀀스 생성
create sequence text_seq start with 1 increment by 1;

create table emp as select eno, ename, job, salary from employee where 1 = 0;

desc emp;
select * from emp;

-- 시퀀스를 eno에 사용하여 데이터 추가
insert into emp values(text_seq.nextval, 'KIM', 'CLERK', 2500);
insert into emp values(text_seq.nextval, 'LEE', 'ANALYST', 3000);
insert into emp values(text_seq.nextval, 'CHOI', 'MANAGER', 4000);
insert into emp values(text_seq.nextval, 'KANG', 'CEO', 4500);
insert into emp values(text_seq.nextval, 'KIMBO', 'SALESMAN', 6500);


select * from emp;

-- 시퀀스 데이터사전 확인
select * from user_sequences;

-- nextval, currval을 확인
-- 다음 시퀀스를 확인, 확인하고 나면 값이 증가됨
select text_seq.nextval from dual;
-- 현재 시퀀스를 확인
select text_seq.currval from dual;


insert into emp values(text_seq.nextval, 'KIMBA', 'CTO', 6800);


-- 시퀀스 삭제
drop sequence dept_seq;

drop table emp;
drop table dept;
drop sequence dept_seq;
drop sequence text_seq;
select * from user_tables;


-- dept 생성
create table dept as select * from department where 1 = 0;

desc dept;
select * from dept;

-- dept dno를 primary key 설정
alter table dept
add constraint dept_dno_pk primary key(dno);
select * from user_constraints where table_name = 'DEPT';

-- dept_seq 생성
create sequence dept_seq start with 10 increment by 10;
select * from user_sequences;

-- dept_seq 데이터 5건 추가
insert into dept values(dept_seq.nextval, 'ACCOUNTING', 'NEW YORK');
insert into dept values(dept_seq.nextval, 'RESEARCH', 'DALLAS');
insert into dept values(dept_seq.nextval, 'SALES', 'CHICAGO');
insert into dept values(dept_seq.nextval, 'OPERATIONS', 'BOSTON');
insert into dept values(dept_seq.nextval, 'MAKETING', 'LOS ANGELES');

select * from dept;
commit;

-- dno number(4)로 변경
alter table dept modify dno number(4);

desc dept;

-- dept 시퀀스의 초기값과 증강값 100으로 변경
-- ORA-02283: cannot alter starting sequence number
-- 시작번호는 변경이 불가 -> 시작번호를 변경하게 되면 중복되는 번호가 발생할 수 있기 때문
alter sequence dept_seq start with 100;

-- 증강값은 변경 가능 -> 중복번호가 발생할 가능성이 없기 때문
alter sequence dept_seq increment by 100;
select * from user_sequences;

-- 데이터 추가
insert into dept values(dept_seq.nextval, 'ACCOUNTING', 'INCHEON');
insert into dept values(dept_seq.nextval, 'RESEARCH', 'BUSAN');
insert into dept values(dept_seq.nextval, 'SALES', 'DAEJEON');
insert into dept values(dept_seq.nextval, 'OPERATIONS', 'SEOUL');
insert into dept values(dept_seq.nextval, 'MAKETING', 'KWANGJU');
commit;
select * from dept;
select * from user_sequences;

-- 시퀀스 삭제
drop sequence dept_seq;
drop table dept;
drop view v_hiredate;
-- ###########################################################################
-- 인덱스 데이터사전 확인
select * from user_indexes;
select * from user_constraints;

-- 테이블 생성
create table emp as select * from employee;
create table dept as select * from department;

select * from user_tables where table_name in ('EMP','DEPT');

-- 제약조건 확인, PK, FK, not null, unique -> 고유 인덱스 확인
alter table dept modify dno constraint dept_dno_pk primary key;
alter table dept modify dname constraint dept_dname_u unique;
alter table dept modify loc constraint dept_loc_nn not null;

select * from user_constraints where table_name in ('DEPT');
select * from user_indexes where table_name in ('DEPT');

alter table emp modify eno constraint emp_eno_pk primary key;
alter table emp modify dno constraint emp_dno_nn not null;
alter table emp modify dno constraint emp_dno_fk references dept;

-- primary key와 unique 제약조건에 자동으로 생성되는 고유 인덱스 확인
select * from user_constraints where table_name in ('EMP','DEPT');
select * from user_indexes where table_name in ('EMP','DEPT');

-- 1. 고유 인덱스 생성
-- emp 테이블의 ename 컬럼에 고유 인덱스 생성
create unique index idx_emp_ename on emp(ename);


select * from user_indexes where table_name in ('DEPT', 'EMP');

-- 1. 고유 인덱스 검증
-- ORA-00001: unique constraint (HM01.IDX_EMP_ENAME) violated
-- ename에 unique 제약조건이 설정되었기 때문에 중복을 허용하지 않는다.
insert into emp(eno, ename, dno) values (9000, 'SCOTT', 10);

select * from user_indexes where table_name in ('DEPT', 'EMP');

-- 중복된 값이 있는 job에 고유 인덱스 설정
-- ORA-01452: cannot CREATE UNIQUE INDEX; duplicate keys found
-- job에는 이미 중복되는 값이 존재하므로, 고유 인덱스를 생성할 수 없다.
create unique index idx_emp_job on emp(job);

-- 2. 비고유 인덱스 생성
-- job에 비고유 인덱스 설정
-- uniqueness -> nonunique 라는 값을 확인
create index idx_emp_job on emp(job);

select * from user_indexes where table_name in ('DEPT', 'EMP');

-- 3. 인덱스 삭제
drop index idx_emp_job;
drop index idx_emp_ename;

-- primary key와 unique 제약조건에 걸려있는 인덱스는 삭제가 불가하다.
-- ORA-02429: cannot drop index used for enforcement of unique/primary key
drop index emp_eno_pk;

select * from user_indexes where table_name in ('DEPT', 'EMP');

-- 3. 결합 인덱스 생성
create index idx_dept_com on dept(dname, loc);

-- 4. 함수 기반 인덱스 생성
-- index_type 컬럼의 값이 FUNCTION-BASED NORMAL로 설정됨
create index idx_emp_salary on emp(salary+nvl(commission,0));
select * from user_indexes where table_name in ('DEPT', 'EMP');

select * from user_tables;
drop table emp;
drop table dept;

select * from user_views;
select * from user_sequences;
select * from user_indexes;

-- 관리자 기능
-- 내일은 sql 파일에서 작업할 일이 없음.










































































































