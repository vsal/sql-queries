# List of stores by country: merchant_name, store_id, address, city, zip, PCN IDs present?, MID.
WITH T1 as (
        select
                m.merchant_name,
                s.id,
                s.address_one,
                s.city,
                s.zipcode,
                (
                        case
                                when (
                                        si.financial_institution_id = 3
                                        and si.identifier is not null
                                ) then 1
                                else 0
                        end
                ) as Master,
                (
                        case
                                when (
                                        si.financial_institution_id = 5
                                        and si.identifier is not null
                                ) then 1
                                else 0
                        end
                ) as Visa,
                (
                        case
                                when (
                                        si.financial_institution_id = 7
                                        and si.identifier is not null
                                ) then 1
                                else 0
                        end
                ) as Amex
        from
                merchant m
                left join merchant_store ms on ms.merchant_id = m.id
                left join store_identifier si on si.store_id = ms.store_id
                left join store s on ms.store_id = s.id
        where
                m.country = 'GBR'
)
select
        merchant_name,
        id as store_id,
        address_one,
        city,
        zipcode,
        IF (sum(Master) > 0, 'TRUE', 'FALSE') as MasterCard,
        IF (sum(Visa) > 0, 'TRUE', 'FALSE') as Visa,
        IF (sum(Amex) > 0, 'TRUE', 'FALSE') as Amex,
        (
                select
                        group_concat(
                                distinct mid_aka_caid
                                order by
                                        mid_aka_caid SEPARATOR '-'
                        )
                from
                        merchant_onboard_request
                where
                        store_id = T1.id
        ) as mid_aka_caid
from
        T1
group by
        id,
        merchant_name,
        address_one,
        city,
        zipcode;