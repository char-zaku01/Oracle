-- 250909 (화)
/*
< DML, Data Manipulation Language 데디터 조작어 >
- 데이터를 조작하는 언어
- select , insert, update, delete

< DDL, Data Definition Language 데이터 정의어>
- 테이블을 생성하고, 변경하고, 삭제하는 언어
1. create table (테이블 생성)
2. alter table (테이블 구조 변경)
3. drop table (테이블 삭제)
4. rename (테이블명 변경)
5. truncate (테이블 초기화)

< 데이터 타입 >
1. 숫자
- 정수 : number(자릿수), 자릿수를 생략하면 기본 11자로 사용함.
- 실수 : number(전체자릿수, 소수점자리수), 소수점도 자릿수에 포함됨.
2. 문자열 - 홀따옴표로 감쌈
- 고정형 : char(자릿수)
- 가변형 : varchar2(자릿수)
3. 날짜
- date : 날짜만
- timestamp : 날짜와 시간, 밀리세컨드 사용, 시차]

< create table 기본 형식 >
create table 테이블명 (
컬럼명 데이터타입 제약조건,
컬렁명 데이터타입 제약조건,
. . .
);

< 데이터 사전 (Data Dictionary) >
- 사용자가 생성한 객체를 확인할 수 있도록 오라클에서 사전으로 만들어 관리하는 것
- 오라클에만 존재
- user_tables : 사용자가 생성한 테이블에 관한 정보를 확인하는 것


*/

-- employee, department table 테이블을 참고
-- [ 1. 테이블 생성 ]
-- 1-1. 테이블 생성 1번
create table dept (
dno number(2),
dname varchar2(14),
loc varchar2(13)
);

-- 테이블 구조 확인
desc dept;
--테이블 데이터 확인
select * from dept;

-- 1-2. 테이블 생성 2번 -> 기존 테이블을 복제하여 생성
-- 서브쿼리를 사용
-- 테이블의 구조와 데이터를 모두 복제함.
-- 제약조건은 복제되지 않음.
create table dept2 as select * from department;

desc dept2;
select * from dept2;

-- 1-3. 테이블 생성 3번 -> 기존 테이블을 복제하여 생성(데이터는 복제하지 않음)
-- 테이블의 구조만 복제하고, 데이터는 복제하지 않음.
create table dept3 as select * from department where 1 = 0;

desc dept3;
select * from dept3;

-- 1-4. 테이블 생성 4번 -> 기존 테이블에서 원하는 컬럼만 복제
-- department 테이블에서 dno, dname만 복사
create table dept4 as select dno, dname from department;

desc dept4;
select * from dept4;

-- 1-5. 테이블 생성 5번 -> 기존 테이블에서 수식을 만들어 컬럼으로 저장
-- employee 테이블에서 20번과 30번 부서에서 근무하는 사원의 사번, 사원명, 연봉, 성과급, 총연봉 컬럼을 새로운 테이블로 생성
create table emp1
as select eno, ename, salary, nvl(commission,0) COMMISSION, salary+nvl(commission, 0) T_SALARY 
from employee where dno in(20,30);

desc emp1;
select * from emp1;

-- 모든 테이블 확인
select * from user_tables;
select table_name from user_tables;

-- [ 2. 테이블 제거 ]
drop table emp1;

desc emp1;
select * from emp1;

drop table dept1;
drop table dept2;
drop table dept3;
drop table dept4;

select table_name from user_tables;
drop table dept;

select table_name from uset_tables;

-- [ 3. 테이블의 구조 변경 ]
-- 1. 컬럼 추가, 컬럼 삭제, 컬럼명 변경, 컴럼의 데이터 타입 변경
create table emp as select * from employee;
 
desc emp;
select * from emp;


-- 3-1. 컬럼 추가 
-- birthday date 컬럼 추가
alter table emp add birthday date;

desc emp;
select * from emp;

-- 3-2. 컬럼 삭제
-- commission 컬럼을 삭제

alter table emp drop column commission;

desc emp;
select * from emp;

-- 3-3. 컬럼명 변경
-- salary를 sal로 변경
alter table emp rename column salary to sal;

desc emp;

select * from emp;

-- 3-4. 컬럼 타입 변경
-- ename의 데이터타입을 varchar2 (20자리로 변경)

alter table emp modify ename varchar2(20);

desc emp;

select * from emp;

-- [ 4. 테이블명 변경 ]
rename emp to emp2;

desc emp;

select * from emp2;

-- [ 5. 테이블 초기화 ] 
-- 테이블의 구조는 그대로 있고, 데이터를 초기화하는 것.
truncate table emp2;

desc emp2;
select * from emp2;

--#############################################################################

/*
< DML >
- CRUD
1. C(Create) -> insert : 데이터 추가(삽입)
2. R(Read)   -> select : 데이터 조회(검색)
3. U(Update) -> update : 데이터 수정(변경)
4. D(Delete) -> delete : 데이터 삭제

< insert문의 기본 형식  >
insert into 테이블명(컬럼명, 컬럼명2, . . .) value(값1, 값2,. . .)
*/

select table_name from user_tables;
drop table emp2;
drop table dept3;
drop table emp1;

-- 테이블 생성
-- eno, ename, job, salary
create table emp (
eno number(4),
ename varchar2(10),
job varchar2(20),
salary number(7,2)
);

desc emp;
select * from emp;

-- [ 1. 데이터 추가 ]
-- 해결 : commit을 실행한다.
-- 주의 : 반드시 서버에서 확인해야 한다.
-- ★ select를 제외한 모든 DML문은 반드시 commit을 하고 확인해야 한다.
-- TCL: commit(커밋): 최종적으로 확정한다. 최종적으로 서버에 추가(변경, 삭제)하는 작업을 반영함.

-- 1-1. 데이터 추가 - 기본 방법

insert into emp(eno, ename, job, salary) values(7369, 'SMITH', 'CLERK', 800);
commit;
select * from emp;

-- 1-2. 데이터 추가 - 모든 컬럼명을 생략할 때는 컬럼의 순서를 지키고 누락없이 입력해야 함.
insert into emp values(7499, 'ALLEN', 'SALESMAN', 1600);
commit;
select * from emp;

-- 1-3. 데이터 추가 - 컬럼에 대한 값을 생략할 때는 컬럼명을 반드시 적어야 한다.
insert into emp(eno, ename, job) values(7521, 'JONES', 'MANAGER');
commit;
select * from emp;

-- 1-4. 데이터 추가 - 컬럼명을 생략하고자 할 때, 컬럼에 해당하는 값에 null을 써주면 된다. 
insert into emp values(7654, 'MARTIN', 'SALESMAN', null);
commit;
select * from emp;

-- 1-5. 데이터 추가 - 컬럼명의 순서를 바꿔서 작성했다면, 값의 순서도 바꾸어 입력해야 한다.
insert into emp(ename, eno, salary, job) values('BLAKE', 7698, 2580, 'MANAGER');
commit;
select * from emp;

/*
< 테이블 생성과 데이터 추가에 대한 확인학습 >
문제1) department 테이블을 참고하여 dept 테이블을 직접 생성하시오.
문제2) department 테이블을 참고하여 dept 테이블에 4개의 테이블을 추가하고, 1개의 데이터는 아래의 데이터를 추가하시오.
- 50, MAKETING,LA 
- 데이터를 추가할 때 , insert의 5가지 방법을 사용하여 추가하시오.



*/
-- 테이블 생성
create table dept (
dno number (4),
dname varchar2 (10),
loc varchar2 (10)
);

select table_name from user_tables;

select * from dept;

-- 데이터 추가 1
insert into dept(dno, dname, loc) values(10, 'ACCOUNTING', 'NEWYORK');
commit;
select * from dept;

-- 데이터 추가 2
insert into dept values(20, 'RESEARCH', 'DALLAS');
commit;
select * from dept;

insert into dept values(30, 'SALES', 'CHICAGO');
commit;
select * from dept;

insert into dept values(40, 'OPERATION', 'BOSTON');
commit;
select * from dept;

insert into dept values(50, 'MAKETING', 'LOSANGELES');
commit;
select * from dept;

/*
[ 2. 데이터 수정 ]
1. update문을 사용

< update문의 기본 형식 >
update 테이블명
set 변경 내용, . . .
where 변경 조건 

*/

drop table emp;
drop table dept;

-- 테이블의 구조와 데이터를 모두 복제
create table emp as select * from employee;

desc emp;
select * from emp;

create table dept as select * from department;

select * from dept;

-- 문제1) 사번이 7788인 사원의 연봉을 3500으로 수정하시오.commit을 해야 서버에도 적용

update emp
set salary = 3500
where eno = 7788;

desc emp;

select * from emp;

commit;

-- 문제2) 사원명이 SCOTT 사원의 부서번호를 40, 업무를 MANAGER 로 변경하시오.
update emp
set dno = 40, job = 'MANAGER'
where ename = 'SCOTT';
commit;
select * from emp;


/*
< 데이터 수정에 대한 확인 학습 >
-- 문제1) 10번 부서의 부서명을 PROGRAMMING으로 수정하시오.

-- 문제2) 20번 부서의 부서명과 지역명을, PROGRAMMING과 SEOUL로 수정하시오.

-- 문제3) 10번 부서의 지역명을 30번 부서의 지역명으로 수정하시오.
update dept
set loc = (select loc from dept where dno = 30)
where  dno = 10;
-- 문제4) 40번 부서의 부서명과 지역명을 30번 부서의 부서명과 지역명으로 수정하시오.
update dept
set (dname,loc) = (select, loc from dept where dno = 30)
where dno = 40;
-- 문제5) dept 테이블의 모든 부서의 지역명을 seoul로 변경하시오
-- where 조건을 생략하면 모든 데이터의 대한 변경이 된다.
update dept
set loc = 'SEOUL'
*/

update dept
set dname = 'PROGRAMMING'
where dname = 'ACCOUNTING';

select * from dept;

update dept
set loc = 'SEOUL', dname = 'PROGRAMMING'
where dno = 20;

select * from dept;

update dept
set loc = 'CHICAGO'
where dno = 10;

select * from dept;

update dept
set dname = 'SALES', loc = 'CHICAGO'
where dno = 40;

commit;

select * from dept;

update dept
set loc = 'SEOUL'
where dno in(10,20,30,40);
commit;

select * from dept;

/*
[ 3. 데이터 삭제 ]
- delete문을 사용
<delete from 기본 형식 >
delete from  테이블명
where 조건

*/

drop table emp;
drop table dept;

create table emp as select * from employee;
create table dept as select * from department;

desc emp;
select * from emp;

desc dept;

select * from dept;

-- 문제1) emp 테이블에서 사번이 7934인 사원의 정보를 삭제하시오.
delete from emp where eno = 7934;
commit;
select * from emp;


-- 문제2) emp 테이블에서 업무가 ANANLYST인 사원의 정보를 삭제하시오.
delete from emp where job = 'ANALYST';
commit;
select * from emp;
-- 문제3) emp 테이블에서 업무가 CLERK 이면서 연봉이 1000 미만인 사원의 정보를 삭제하시오.
delete from emp where job = 'CLERK' and salary < 1000;

select * from emp;
-- 문제4) emp 테이블에서 사원명이 N으로 끝나는 사원의 정보를 삭제하시오.
delete from emp where ename like '%N';

select * from emp;
-- 문제5) emp 테이블에서 SALES 부서에서 근무하는 사원의 정보를 삭제하시오.
/*
delete from emp
where dno = (select dno from dept where dname = 'SALES');
select * from emp;
*/
delete from dept where dname = 'SALES';

select * from dept;

-- 문제6) emp 테이블에서 업무가 MANAGER 또는 PRESIDENT이면서 연봉이 2500 이상인 사원의 정보를 삭제하시오.
delete from emp where job = 'MANAGER, PRESIDENT' and salary > 2500;

select * from emp;
-- 문제7) emp 테이블에서 모든 사원의 정보를 삭제하시오.
-- delete 문에서 where절을 생략하면 모든 데이터를 삭제하게 됨.
delete from emp;
commit;
select * from emp;

/*
< truncate 와 delete 의 차이점 >


*/












