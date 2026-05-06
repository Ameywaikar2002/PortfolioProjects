--CLEANING DATA USING SQL QUERIES
SELECT *
FROM PortfolioProject..NashvilleHousing

--------------------------------------------------------------------------------------------------------

--USING STANDARDIZE DATE FORMAT 
SELECT SaleDateConverted, CONVERT(Date , SaleDate)
from PortfolioProject..NashvilleHousing

--this below query was not making changes so had to use ALTER table
--UPDATE NashvilleHousing
--SET SaleDate = CONVERT(Date , SaleDate)

ALTER TABLE NashvilleHousing
ADD SaleDateConverted Date;


UPDATE NashvilleHousing
SET SaleDateConverted = CONVERT(Date , SaleDate)

-----------------------------------------------------------------------------------------------------------

--POPULATE PROPERTY ADDRESS DATA
SELECT PropertyAddress 
FROM PortfolioProject..NashvilleHousing
where PropertyAddress is null
order by ParcelID
-- on observations i came to know that the same parcel ids have the same property address...so iam going to use cases to populate the property address and fill in the null values

SELECT a.ParcelID , b.ParcelID , a.PropertyAddress , b.PropertyAddress , ISNULL(a.PropertyAddress , b.PropertyAddress)
FROM PortfolioProject..NashvilleHousing a
JOIN
PortfolioProject..NashvilleHousing b
ON
a.ParcelID = b.ParcelID
and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress , b.PropertyAddress)
FROM PortfolioProject..NashvilleHousing a
JOIN
PortfolioProject..NashvilleHousing b
ON
a.ParcelID = b.ParcelID
and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null
--------------------------------------------------------------------------------------------------------------------------------

--BREAKING OUT ADDRESSES INTO INDIVIDUAL COLUMNS(ADDRESS, CITY, STATE)
SELECT PropertyAddress 
FROM PortfolioProject..NashvilleHousing

SELECT 
SUBSTRING(PropertyAddress , 1 , CHARINDEX(',', PropertyAddress)-1) as Address, 
SUBSTRING(PropertyAddress , CHARINDEX(',', PropertyAddress) + 1) as City
--or maybe SUBSTRING(PropertyAddress , CHARINDEX(',', PropertyAddress) + 1, LEN(PropertyAddress) as City inplaceof second substring query because both are giving the same output


FROM PortfolioProject..NashvilleHousing


ALTER TABLE NashvilleHousing
ADD PropSplitAddress nvarchar(255);

UPDATE NashvilleHousing
SET PropSplitAddress = SUBSTRING(PropertyAddress , 1 , CHARINDEX(',', PropertyAddress)-1)

ALTER TABLE NashvilleHousing
ADD PropSplitCity nvarchar(255);

UPDATE NashvilleHousing
SET PropSplitCity = SUBSTRING(PropertyAddress , CHARINDEX(',', PropertyAddress) + 1)

SELECT * 
FROM PortfolioProject..NashvilleHousing
-------------------------------------------------------------------------------------------------------------------------

--POPULATING OWNER ADDRESS BUT IN DIFFERENT METHOD
SELECT OwnerAddress
FROM PortfolioProject..NashvilleHousing

SELECT 
PARSENAME(REPLACE(OwnerAddress, ',' ,'.'),3) AS ADRESSS,
PARSENAME(REPLACE(OwnerAddress, ',' ,'.'),2) AS CITYNAME,
PARSENAME(REPLACE(OwnerAddress, ',' ,'.'),1) AS STATE
FROM PortfolioProject..NashvilleHousing


ALTER TABLE NashvilleHousing
ADD OwnerSplitAddress nvarchar(255);

UPDATE NashvilleHousing
SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',' ,'.'),3)

ALTER TABLE NashvilleHousing
ADD OwnerSplitCity nvarchar(255);

UPDATE NashvilleHousing
SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',' ,'.'),2)

ALTER TABLE NashvilleHousing
ADD OwnerSplitState nvarchar(255);

UPDATE NashvilleHousing
SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',' ,'.'),1)

SELECT *
FROM PortfolioProject..NashvilleHousing
--@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

--CHANGE Y and N to Yes and No in SoldAsVacant Field
SELECT DISTINCT(SoldAsVacant) , COUNT(SoldAsVacant)
FROM PortfolioProject..NashvilleHousing
group by SoldAsVacant
order by 2


SELECT SoldAsVacant,
CASE WHEN SoldAsVacant='Y' THEN 'Yes'
     WHEN SoldAsVacant='N' THEN 'No'
	 ELSE SoldAsVacant
	 END AS NEWSOLDASVACANT
FROM PortfolioProject..NashvilleHousing

UPDATE NashvilleHousing
SET SoldAsVacant = CASE WHEN SoldAsVacant='Y' THEN 'Yes'
     WHEN SoldAsVacant='N' THEN 'No'
	 ELSE SoldAsVacant
	 END
-----------------------------------------------------------------------------------------------------------------------------

--REMOVE DUPLICATES
WITH RowNumCTE AS(
SELECT *,
     ROW_NUMBER() OVER(
	 PARTITION BY ParcelID,
	              PropertyAddress,
				  SalePrice,
				  SaleDate,
				  LegalReference
				  ORDER BY
				        UniqueID
					   )row_num
FROM PortfolioProject..NashvilleHousing
--ORDER BY ParcelID
)

DELETE
FROM RowNumCTE
WHERE row_num>1
--ORDER BY PropertyAddress
--$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$$

--DELETE UNUSED COLUMNS

SELECT * 
FROM PortfolioProject..NashvilleHousing

ALTER TABLE PortfolioProject..NashvilleHousing
DROP COLUMN OwnerAddress, PropertyAddress

ALTER TABLE PortfolioProject..NashvilleHousing
DROP COLUMN SaleDate
