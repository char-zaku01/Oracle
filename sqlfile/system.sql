-- 부여한 권한 확인
select * from user_tab_privs;

-- 사용자 확인 -> default_tablespace가 users로 바꿔어야 테이블 생성 권한이 생김
select * from dba_users;

-- 사용자 5명 생성
create user user01 identified by 1234;
create user user02 identified by 1234;
create user user03 identified by 1234;
create user user04 identified by 1234;
create user user05 identified by 1234;

-- create session(접속) 권한 부여
grant create session to user01;
grant create session to user02;
grant create session to user03;
grant create session to user04;
grant create session to user05;

-- 테이블 스페이스의 소유자 변경
alter user user01 default tablespace users quota unlimited on users;
alter user user02 default tablespace users quota unlimited on users;
alter user user03 default tablespace users quota unlimited on users;
alter user user04 default tablespace users quota unlimited on users;
alter user user05 default tablespace users quota unlimited on users;







































































































































