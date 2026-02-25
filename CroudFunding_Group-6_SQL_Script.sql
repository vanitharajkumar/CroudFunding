                                                 # 1) convert epoch to natural time

select *, FROM_UNIXTIME(created_at) as created_date,FROM_UNIXTIME(deadline) as deadline_date,FROM_UNIXTIME(updated_at) as updated_date,FROM_UNIXTIME(state_changed_at) as state_changed_date,
FROM_UNIXTIME(successful_at) as successful_date,FROM_UNIXTIME(launched_at) as launched_date from projects;


                                                   # 2) calender table

select  YEAR(created_date)as year,
month(created_date) as month_no,monthname(created_date) as month_name,concat("Q",QUARTER(created_date)) as quarter,
concat(year(created_date),"-",left(monthname(created_date),3)) as yyyymmm,
week(created_date)as week_no,dayname(created_date)as weekdayname,
concat( "FM", if ( month(created_date)>3,month(created_date)-3,month(created_date)+9))as financial_month,
concat( "FQ", if ( QUARTER(created_date)>1, QUARTER(created_date)-1, QUARTER(created_date)+3))as financial_quarter,
dayofweek(created_date)as daynumber from
(select *, FROM_UNIXTIME(created_at) as created_date from projects)as a;


                         #4. Convert the Goal amount into USD using the Static USD Rate.

 select goal*static_usd_rate from(select * from projects)as a;



                                                       #5. Projects Overview KPI :
    # Total Number of Projects based on outcome 
     #Total Number of Projects based on Locations
     #Total Number of Projects based on  Category
     #Total Number of Projects created by Year , Quarter , Month


               #  Total Number of  project based on outcome


select state,count(*) as total_projects from projects
group by state
order by total_projects desc;


            #Total number of projets based on location

select country,count(*) as total_projects from projects
group by country
order by total_projects desc;

            #Total project based on category

select c.name,count(p.projectid) as total_projects
from projects p join category c 
on p.category_id=c.id
group by c.name
order by total_projects desc;

          # Total project based on month,year,quarter


select  YEAR(created_date)as year,
QUARTER(created_date) as quarter,
monthname(created_date) as month,count(*) as total_projects from
(select *, FROM_UNIXTIME(created_at) as created_date,FROM_UNIXTIME(deadline) as deadline_date,FROM_UNIXTIME(updated_at) as updated_date,FROM_UNIXTIME(state_changed_at) as state_changed_date,
FROM_UNIXTIME(successful_at) as successful_date,FROM_UNIXTIME(launched_at) as launched_date from projects)as a
group by  YEAR(created_date),QUARTER(created_date),monthname(created_date)
order by YEAR(created_date) desc,QUARTER(created_date),monthname(created_date);

 
 #6.  Successful Projects
    # Amount Raised 
     #Number of Backers
     #Avg NUmber of Days for successful projects

 
        #amount raised
 
 
select name as Project_name,state,(goal*static_usd_rate)as amount_raised from projects
where state="successful"
order by amount_raised desc;

#successful project by backers

select name as project_name,state,backers_count from projects
where state="successful"
order by backers_count desc;

#average number of days

select (count(case when state="successful" then 1 end)*100.0/count(*))as successful_percentage from projects;

#7 . Top Successful Projects :
   # Based on Number of Backers
    #Based on Amount Raised.
    
    
                    # TOP 10 successful project Based on Number of Backers
    
    select * from( select name as project_name,state,backers_count,dense_rank()over(order by backers_count desc)as dnrk from projects
    where state="successful" )ab
    where dnrk<11;
    
    
    
				     # TOP 10 successful project Based on Amount Raised.
    
    select * from(select name as project_name,state,goal*static_usd_rate as Amount_raised,dense_rank()over(order by goal*static_usd_rate desc)as drnk from projects
    where state="successful")as a
    where drnk<11; 
    
    
    
#8. Percentage of Successful Projects overall
   #Percentage of Successful Projects  by Category
   #Percentage of Successful Projects by Year , Month etc..
   #Percentage of Successful projects by Goal Range ( decide the range as per your need )




#successful project by category
select c.name as category_name,count(p.projectid) as total_projects,count(case when p.state="successful" then 1 end)as successful_projects,
(count(case when p.state="successful"then 1 end)*100.0/count(p.projectid))as success_percentage from projects p join category c
on p.category_id=c.id
group by c.name
order by success_percentage desc;


#Percentage of Successful Projects by Year , Month etc..


select year(created_date) as year,monthname(created_date) as month_name,
count(case when state="successful" then 1 end)as successful_projects,
concat((count(case when state="successful"then 1 end)*100/count(projectid)),"%")as success_percentage from
(select *, FROM_UNIXTIME(created_at) as created_date from projects)as a
group by year,month_name;

#percentage of successful projects

select 
case when(goal*static_usd_rate)  < 5000 then "less then 5000" when
(goal*static_usd_rate) between 5000 and 20000 then "5000 to 20000"
when (goal*static_usd_rate) between 20000 and 50000 then "20000 to 50000"
when (goal*static_usd_rate) between 50000 and 100000 then "50000 to 100000"
else "greater than 100000" end as goal_range,count(projectid) as total_projects,
count(case when state="successful" then 1 end) as successful_projects,
(count(case when state="successful" then 1 end)*100.0/count(ProjectID))as success_percentage from projects 
group by goal_range
order by success_percentage desc;

