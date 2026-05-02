SELECT *
FROM PortfolioProject..CovidDeaths$
where continent is not null
ORDER BY 3,4

SELECT * 
FROM PortfolioProject..CovidVaccinations$
ORDER BY 3,4

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM PortfolioProject..CovidDeaths$
where continent is not null
ORDER BY 1,2

--LOOKING AT TOTAL CASES VS TOTAL DEATHS
--shows the likelihood of dying if you contract covid in your country
SELECT location, date, total_cases,  total_deaths , (total_deaths/total_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths$
where continent is not null
--where location='India'
ORDER BY 1,2

--LOOKING AT TOTAL CASES VS POPULATION
--shows what percentage of population got covid
SELECT location, date, total_cases,  population , (total_cases/population)*100 AS PopulationPercentage
FROM PortfolioProject..CovidDeaths$
where continent is not null
--where location='India'
ORDER BY 1,2

--COUNTRIES WITH HIGHEST INFECTION RATE COMPARED TO POPULATION
SELECT location, population, MAX(total_cases) AS HighestInfectionCount,  MAX((total_cases/population))*100 AS PopulationPercentage
FROM PortfolioProject..CovidDeaths$
where continent is not null
--where location='India'
Group by location,population
ORDER BY PopulationPercentage desc

--COUNTRIES WITH HIGHEST DEATH COUNT PER POPULATION
SELECT location, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths$
where continent is not null
--where location='India'
Group by location
ORDER BY TotalDeathCount desc

--LET'S SEE FROM CONTINENT POV
--SHOWING CONTINENTS WITH HIGHEST DEATH COUNT PER POPULATION
SELECT continent, MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths$
where continent is NOT null
--where location='India'
Group by continent
ORDER BY TotalDeathCount desc

--GLOBAL NUMBERS
SELECT  SUM(new_cases) as TotalCases, SUM(cast(new_deaths as int)) as TotalDeaths, SUM(cast(new_deaths as int))/SUM(new_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths$
where continent is not null
--where location='India'
--GROUP BY date
ORDER BY 1,2

------------------------------------------------------------------------------------------------------------------------------------------------------------------

--LOOKING AT TOTAL POPULATION VS VACCINATION
SELECT *
FROM PortfolioProject..CovidDeaths$ dea
JOIN
PortfolioProject..CovidVaccinations$ vac
on dea.location = vac.location
and
dea.date = vac.date
--@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
SELECT dea.continent , dea.location , dea.date, dea.population ,vac.new_vaccinations, 
SUM(CONVERT(int , vac.new_vaccinations)) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN
PortfolioProject..CovidVaccinations$ vac
on dea.location = vac.location
and
dea.date = vac.date
where dea.continent is not null
order by 2,3


--USE CTE
With PopvsVac (Continent , Location , Date, Population , NEW_VACCINATIONS, RollingPeopleVaccinated)
AS
(
SELECT dea.continent , dea.location , dea.date, dea.population ,vac.new_vaccinations, 
SUM(CONVERT(int , vac.new_vaccinations)) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN
PortfolioProject..CovidVaccinations$ vac
on dea.location = vac.location
and
dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
SELECT * , (RollingPeopleVaccinated/population)*100 AS ROLLINGPERCENTAGE
FROM PopvsVac 


--TEMP TABLE
DROP TABLE if exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
CONTINENT nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_Vaccinations numeric,
RollingPeopleVaccinated numeric)

INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent , dea.location , dea.date, dea.population ,vac.new_vaccinations, 
SUM(CONVERT(int , vac.new_vaccinations)) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN
PortfolioProject..CovidVaccinations$ vac
on dea.location = vac.location
and
dea.date = vac.date
--where dea.continent is not null
--order by 2,3

SELECT * , (RollingPeopleVaccinated/population)*100 AS ROLLINGPERCENTAGE
FROM #PercentPopulationVaccinated 


--Creating view to store data for later visualizations

CREATE VIEW PercentPopulationVaccinated as

SELECT dea.continent , dea.location , dea.date, dea.population ,vac.new_vaccinations, 
SUM(CONVERT(int , vac.new_vaccinations)) over (partition by dea.location order by dea.location , dea.date) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN
PortfolioProject..CovidVaccinations$ vac
on dea.location = vac.location
and
dea.date = vac.date
where dea.continent is not null
--order by 2,3

SELECT * 
FROM PercentPopulationVaccinated