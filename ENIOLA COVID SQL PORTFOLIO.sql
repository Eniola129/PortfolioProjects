SELECT *
FROM PortfolioProject..CovidDeaths
ORDER BY 3,4

--SELECT *
--FROM PortfolioProject..CovidVaccination
--ORDER BY 3,4

--Select the data we'll be using

SELECT Location, date, total_cases, new_cases, total_deaths, population 
FROM PortfolioProject..CovidDeaths
ORDER BY 1,2

--Comparing total cases to total deaths
--Showing likelihood of death if you contract covid in your country

SELECT Location, date, total_cases, total_deaths,(total_deaths/total_cases)*100 as Deathpercentage
FROM PortfolioProject..CovidDeaths
WHERE Location = 'Nigeria'
ORDER BY 1,2

--Comparing total cases to population
--Shows percentage of population that got covid

SELECT Location, date, total_cases, population, (total_cases/population)*100 as PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
WHERE Location = 'Nigeria'
ORDER BY 1,2

--Comparing countries with highest infection rate to population

SELECT Location, population, MAX(total_cases) as HighestInfectionCount, MAX(total_cases/population)*100 PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
--WHERE Location = 'Nigeria'
GROUP by Location, population
ORDER by PercentPopulationInfected desc


--shows countries with highest death count per population

SELECT Location, MAX(cast(Total_deaths as int)) as TotalDeathCount
FROM PortfolioProject..CovidDeaths
--WHERE Location = 'Nigeria'
WHERE continent is not null
GROUP by Location
ORDER by TotalDeathCount desc


--By continents


--shows continent with highest death count

SELECT continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
FROM PortfolioProject..CovidDeaths
--WHERE Location = 'Nigeria'
WHERE continent is not null
GROUP by continent
ORDER by TotalDeathCount desc


--Global numbers

SELECT SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, 
SUM(cast(new_deaths as int))/SUM(new_cases)*100 as Deathpercentage
FROM PortfolioProject..CovidDeaths
--WHERE Location = 'Nigeria'
WHERE continent is not null
--GROUP BY date
ORDER BY 1,2


SELECT *
FROM PortfolioProject..CovidVaccination	


-- comparing total population to vaccinations
	
	SELECT Dea.continent, Dea.location, Dea.date, population, Vac.new_vaccinations
	, SUM(CAST(Vac.new_vaccinations as int)) OVER (PARTITION BY Dea.location ORDER BY Dea.location,
	Dea.date) as RollingPeopleVaccinated
	FROM PortfolioProject..CovidDeaths Dea
	JOIN PortfolioProject..CovidVaccination Vac
	    ON Dea.location = Vac.location
	    AND Dea.date = Vac.date
	WHERE Dea.continent is not null
	ORDER BY 2,3


	--USE CTE

	WITH PopvsVac (Continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
	AS
	(
	SELECT Dea.continent, Dea.location, Dea.date, population, Vac.new_vaccinations
	, SUM(CAST(Vac.new_vaccinations as int)) OVER (PARTITION BY Dea.location ORDER BY Dea.location,
	Dea.date) as RollingPeopleVaccinated
	FROM PortfolioProject..CovidDeaths Dea
	JOIN PortfolioProject..CovidVaccination Vac
	    ON Dea.location = Vac.location
	    AND Dea.date = Vac.date
	WHERE Dea.continent is not null
	--ORDER BY 2,3
)
SELECT *, (RollingPeopleVaccinated/population)*100
FROM PopvsVac


--TEMP TABLE

DROP Table if exists #PercentPopulationVaccinated
CREATE Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
location nvarchar(255),
Date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric,
)


INSERT INTO #PercentPopulationVaccinated
SELECT Dea.continent, Dea.location, Dea.date, population, Vac.new_vaccinations
	, SUM(CAST(Vac.new_vaccinations as int)) OVER (PARTITION BY Dea.location ORDER BY Dea.location,
	Dea.date) as RollingPeopleVaccinated
	FROM PortfolioProject..CovidDeaths Dea
	JOIN PortfolioProject..CovidVaccination Vac
	    ON Dea.location = Vac.location
	    AND Dea.date = Vac.date
	--WHERE Dea.continent is not null
	--ORDER BY 2,3

	SELECT *, (RollingPeopleVaccinated/population)*100
FROM #PercentPopulationVaccinated


-- Creatimg a view to store data for later visualizations

CREATE View PercentPopulationVaccinated as
SELECT Dea.continent, Dea.location, Dea.date, population, Vac.new_vaccinations
	, SUM(CAST(Vac.new_vaccinations as int)) OVER (PARTITION BY Dea.location ORDER BY Dea.location,
	Dea.date) as RollingPeopleVaccinated
	FROM PortfolioProject..CovidDeaths Dea
	JOIN PortfolioProject..CovidVaccination Vac
	    ON Dea.location = Vac.location
	    AND Dea.date = Vac.date
	WHERE Dea.continent is not null
	--ORDER BY 2,3


	SELECT *
	FROM PercentPopulationVaccinated
