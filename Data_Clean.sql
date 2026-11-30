use DataCleaning
select * from DataClean

-- Standardize Date Format

select SaleDateConverted, convert(Date,SaleDate)
from DataClean

update DataClean
set SaleDate = convert(Date,SaleDate)

alter table DataClean
add SaleDateConverted Date;

update DataClean
set SaleDateConverted = convert(Date,SaleDate)

-- Populate Property Address Data

select *
from DataClean
--where PropertyAddress is null
order by ParcelID

select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, isnull(a.PropertyAddress,b.PropertyAddress)
from DataClean a
join DataClean b
on a.ParcelID = b.ParcelID
and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

update a
set PropertyAddress = isnull(a.PropertyAddress,b.PropertyAddress)
from DataClean a
join DataClean b
on a.ParcelID = b.ParcelID
and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

-- Breaking out Address into Individual Columns (Address, City, State)

select PropertyAddress
from DataClean
--where PropertyAddress is null
--order by ParcelID

select
SUBSTRING(PropertyAddress,1,charindex(',', PropertyAddress) -1 ) AS Address
, SUBSTRING(PropertyAddress, charindex(',', PropertyAddress) +1, len(PropertyAddress)) AS Address
from DataClean

alter table DataClean
add PropertySplitAddress Nvarchar(255);

update DataClean
set PropertySplitAddress =SUBSTRING(PropertyAddress,1,charindex(',', PropertyAddress) -1 ) 

alter table DataClean
add PropertySplitCity Nvarchar(255);

update DataClean
set PropertySplitCity = SUBSTRING(PropertyAddress, charindex(',', PropertyAddress) +1, len(PropertyAddress))

select * from DataClean

select OwnerAddress
from DataClean

select 
parsename(replace(OwnerAddress,',','.'), 3)
,parsename(replace(OwnerAddress,',','.'), 2)
,parsename(replace(OwnerAddress,',','.'), 1)
from DataClean

alter table DataClean
add OwnerSplitAddress Nvarchar(255);

update DataClean
set OwnerSplitAddress = parsename(replace(OwnerAddress,',','.'), 3)

alter table DataClean
add OwnerSplitCity Nvarchar(255);

update DataClean
set OwnerSplitCity = parsename(replace(OwnerAddress,',','.'), 2)

alter table DataClean
add OwnerSplitState Nvarchar(255);

update DataClean
set OwnerSplitState = parsename(replace(OwnerAddress,',','.'), 1)

select *
from DataClean

-- Change Y and N to Yes and No on "Sold as Vacant" field

select distinct(SoldAsVacant), count(SoldAsVacant)
from DataClean
group by SoldAsVacant
order by 2

select SoldAsVacant
, case when SoldAsVacant = 'Y' then 'Yes'
       when SoldAsVacant = 'N' then 'No'
       else SoldAsVacant
       end
from DataClean

update DataClean
set SoldAsVacant =case when SoldAsVacant = 'Y' then 'Yes'
       when SoldAsVacant = 'N' then 'No'
       else SoldAsVacant
       end


-- Remove Duplicates
with RowNumCTE AS(
select *,
row_number()over (
partition by ParcelID,
             PropertyAddress,
             SalePrice,
             SaleDate,
             LegalReference
             order by
             UniqueID
             ) row_num
from DataClean
--order by ParcelID
)
select *
from RowNumCTE
where row_num >1
order by PropertyAddress

-- Delete unused columns

select *
from DataClean

alter table DataClean
drop column OwnerAddress, TaxDistrict, PropertyAddress