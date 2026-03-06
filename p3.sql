select * from SQL_Project_3..CovidDeaths where continent is not null order by 3,4

select * from SQL_Project_3..CovidVaccinations order by 3,4

-- Select Data that we are going to be using
select
	location,
	date,
	total_cases,
	new_cases,
	total_deaths,
	population
from SQL_Project_3..CovidDeaths
where continent is not null
order by 1,2

-- Looking at Total Cases vs Total Deaths
-- Shows likelihood of dying if contract covid 
select
	location,
	date,
	total_cases,
	total_deaths,
	round((total_deaths/total_cases)*100, 2) DeathPercentage
from SQL_Project_3..CovidDeaths
where location like '%china%'
order by 1,2

-- Looking at Total Cases vs Population
-- Shows what percentage of population got covid
select
	location,
	date,
	population,
	total_cases,
	(total_cases/population)*100 InfectionPercentage
from SQL_Project_3..CovidDeaths
where location like '%china%'
order by 1,2

-- Looking at Countries with Highest Infection Rate compared to Population
select
	location,
	date,
	population,
	max(total_cases) HighestInfectionCount,
	max((total_cases)/population)*100 InfectionPercentage
from SQL_Project_3..CovidDeaths
--where location like '%china%'
group by location,date,population
order by InfectionPercentage desc

-- Showing Countries with Highest Death Count per Population
select
	location,
	max(cast(total_deaths as int)) TotalDeathCount
from SQL_Project_3..CovidDeaths
--where location like '%china%'
where continent is not null
group by location
order by TotalDeathCount desc

-- Break things down by continent
select
	continent,
	max(cast(total_deaths as int)) TotalDeathCount
from SQL_Project_3..CovidDeaths
--where location like '%china%'
where continent is not null
group by continent
order by TotalDeathCount desc

-- Showing continent with the highest death count per population
select
	continent,
	max(cast(total_deaths as int)) TotalDeathCount
from SQL_Project_3..CovidDeaths
--where location like '%china%'
where continent is not null
group by continent
order by TotalDeathCount desc


select 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(cast(vac.new_vaccinations as int)) over(partition by dea.location order by dea.location, dea.date) RollingPeopleVaccinated,
	(RollingPeopleVaccinated/population)*100
from SQL_Project_3..CovidDeaths dea
join SQL_Project_3..CovidVaccinations vac
on dea.location=vac.location and dea.date=vac.date
where dea.continent is not null
order by 2,3

-- Use CTE
with PopvsVac (Continent, Location, Date, Population, New_Vaccination, RollingPeopleVaccinated)
as
(
	select 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(cast(vac.new_vaccinations as int)) over(partition by dea.location order by dea.location, dea.date) RollingPeopleVaccinated
	--(RollingPeopleVaccinated/population)*100
from SQL_Project_3..CovidDeaths dea
join SQL_Project_3..CovidVaccinations vac
on dea.location=vac.location and dea.date=vac.date
where dea.continent is not null
)
--order by 2,3
select 
	*, (RollingPeopleVaccinated/Population)*100 
from PopvsVac



-- Temp Table
drop table if exists PercentPopulationVaccinated
create table PercentPopulationVaccinated
(
	Continent nvarchar(255),
	Location nvarchar(255),
	Date datetime,
	Population numeric,
	New_vaccination numeric,
	RollingPeopleVaccinated numeric
)

insert into PercentPopulationVaccinated
	select 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	sum(cast(vac.new_vaccinations as int)) over(partition by dea.location order by dea.location, dea.date) RollingPeopleVaccinated
	--(RollingPeopleVaccinated/population)*100
from SQL_Project_3..CovidDeaths dea
join SQL_Project_3..CovidVaccinations vac
on dea.location=vac.location and dea.date=vac.date
where dea.continent is not null
--order by 2,3

select 
	*, (RollingPeopleVaccinated/Population)*100 
from PercentPopulationVaccinated




-- 1.
select 
	sum(new_cases) total_cases,
	sum(cast(new_deaths as int)) total_deaths,
	sum(cast(new_deaths as int))/sum(new_cases)*100 DeathPercentage
from SQL_Project_3..CovidDeaths
where continent is not null
order by 1,2

--2.
select
	location,
	sum(cast(new_deaths as int)) TotalDeathCount
from SQL_Project_3..CovidDeaths
where continent is null and location not in ('World','European Union','International')
group by location
order by TotalDeathCount desc

--3.
select
	location,
	population,
	max(total_cases) HighestInfectionCount,
	max((total_cases)/population)*100 PercentPopulationInfected
from SQL_Project_3..CovidDeaths
group by location,population
order by PercentPopulationInfected desc

--4.
select
	location,
	population,
	date,
	max(total_cases) HighestInfectionCount,
	max((total_cases)/population)*100 PercentPopulationInfected
from SQL_Project_3..CovidDeaths
group by location,population,date
order by PercentPopulationInfected desc
