

# MediPay — Medical Aid Claims & Payments Databases Project

A T-SQL project simulation of a medical aid scheme's claims and payment processing system.

## Tables
- `BenefitPlan`: plan levels  with annual limits
- `Member` : medical aid members linked to a benefit plan
- `Dependant` : family members covered under a primary member
- `Provider` : doctors, dentists and specialists
- `Claim` : claims submitted by members
- `Payment` : payments made for approved claims

## What's Included
- Stored procedures with transaction management (`@@ERROR`)
- Trigger to sync benefit usage on claim approval
- Scalar and table-valued functions
- Cursor SP to notify members near their annual limit
- Queries to help inform reporting

## How to Run
1. Create a new database: `CREATE DATABASE MediPay;`
2. Run scripts in order: `schema → data → procedures → triggers and functions → queries`

## Author
Tshepi42 | [github.com/Tshepi42](https://github.com/Tshepi42)
