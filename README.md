# 🍽️ Swiggy SQL Case Study

## 📌 Project Overview

This project contains a collection of **SQL queries solving real-world business problems** for a food delivery platform similar to **Swiggy**.
The focus is on **customer behavior, restaurant performance, revenue analysis, and growth metrics**.

The queries demonstrate practical usage of:

* Aggregations
* Joins
* Subqueries
* Common Table Expressions (CTEs)
* Window functions (`LAG`, `DENSE_RANK`)
* Date handling and transformations

---

## 🎯 Objectives

The goal of this project is to:

* Analyze customer ordering patterns
* Identify top-performing restaurants
* Measure customer loyalty
* Track month-over-month revenue growth
* Derive business insights from transactional data

---

## 🗂️ Dataset Description

The project assumes the following core tables:

* **users** → customer information
* **orders** → order-level data (date, amount, ratings)
* **order_details** → food items per order
* **restaurants** → restaurant details
* **food** → food catalog
* **menu** → food pricing per restaurant
---

## 📊 Business Questions Covered

* Users who never placed an order
* Average price per dish and food category
* Top restaurant by number of orders (monthly)
* Restaurants with monthly sales above a threshold
* Orders for a customer within a date range
* Restaurants with maximum repeated customers
* Month-over-month revenue growth
* Customer favorite food items
* Average order value per user
* Average restaurant ratings

