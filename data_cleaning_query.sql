/*

Cleaning Data in SQL Query

*/

select
	SaleDate,
	convert(Date, SaleDate)
from SQL_Project_3.dbo.NashvilleHousing

update NashvilleHousing
set SaleDate = convert(Date, SaleDate)

alter table NashvilleHousing
add SaleDateConverted Date

update NashvilleHousing
set SaleDateConverted = convert(Date, SaleDate)


-- Populate Property Address Date
select
	*
from SQL_Project_3..NashvilleHousing
--where PropertyAddress is null
order by ParcelID

select
	a.ParcelID,
	a.PropertyAddress,
	b.ParcelID,
	b.PropertyAddress,
	isnull(a.PropertyAddress, b.PropertyAddress)
from SQL_Project_3..NashvilleHousing a
join SQL_Project_3..NashvilleHousing b
	on a.ParcelID = b.ParcelID
	and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

update a
set PropertyAddress = isnull(a.PropertyAddress, b.PropertyAddress)
from SQL_Project_3..NashvilleHousing a
join SQL_Project_3..NashvilleHousing b
	on a.ParcelID = b.ParcelID
	and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null


-- Breaking out Address into Individual Columns (Address, City, State)
select
	PropertyAddress
from SQL_Project_3..NashvilleHousing

select
	substring(PropertyAddress, 1, charindex(',', PropertyAddress)-1) Address1,
	substring(PropertyAddress, charindex(',', PropertyAddress)+1, len(PropertyAddress)) Address2
from SQL_Project_3..NashvilleHousing

alter table NashvilleHousing
add PropertySplitAddress nvarchar(255)

update NashvilleHousing
set PropertySplitAddress = substring(PropertyAddress, 1, charindex(',', PropertyAddress)-1)

alter table NashvilleHousing
add PropertySplitCity nvarchar(255)

update NashvilleHousing
set PropertySplitCity = substring(PropertyAddress, charindex(',', PropertyAddress)+1, len(PropertyAddress))

select * from SQL_Project_3..NashvilleHousing

select
	OwnerAddress
from SQL_Project_3..NashvilleHousing

select
	parsename(replace(OwnerAddress, ',', '.'), 3),
	parsename(replace(OwnerAddress, ',', '.'), 2),
	parsename(replace(OwnerAddress, ',', '.'), 1)
from SQL_Project_3..NashvilleHousing

alter table NashvilleHousing
add OwnerSplitAddress nvarchar(255)

update NashvilleHousing
set OwnerSplitAddress = parsename(replace(OwnerAddress, ',', '.'), 3)

alter table NashvilleHousing
add OwnerSplitCity nvarchar(255)

update NashvilleHousing
set OwnerSplitCity = parsename(replace(OwnerAddress, ',', '.'), 2)

alter table NashvilleHousing
add OwnerSplitState nvarchar(255)

update NashvilleHousing
set OwnerSplitState = parsename(replace(OwnerAddress, ',', '.'), 1)

select * from SQL_Project_3..NashvilleHousing

select distinct(SoldAsVacant), count(SoldAsVacant)
from SQL_Project_3..NashvilleHousing
group by SoldAsVacant
order by 2

select 
	SoldAsVacant,
	case when SoldAsVacant = 'Y' then 'Yes'
		 when SoldAsVacant = 'N' then 'No'
		 else SoldAsVacant
	end		 
from SQL_Project_3..NashvilleHousing

update NashvilleHousing
set SoldAsVacant = 
	case when SoldAsVacant = 'Y' then 'Yes'
		 when SoldAsVacant = 'N' then 'No'
		 else SoldAsVacant
	end		 
from SQL_Project_3..NashvilleHousing


-- Remove Duplicates
with RowNumCTE as
(
	select
		*,
		row_number() over(partition by ParcelID, PropertyAddress, SalePrice, SaleDate, LegalReference order by UniqueID) row_num
	from SQL_Project_3..NashvilleHousing
)
delete
from RowNumCTE
where row_num > 1
--order by PropertyAddress

-- Check
select * from RowNumCTE where row_num >1


-- Delete Unused Column
select *
from SQL_Project_3..NashvilleHousing

alter table SQL_Project_3..NashvilleHousing
drop column OwnerAddress, TaxDistrict, PropertyAddress

alter table SQL_Project_3..NashvilleHousing
drop column SaleDate