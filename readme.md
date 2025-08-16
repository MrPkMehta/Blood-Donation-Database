# Blood Donation Database Project

## Overview

The **Blood Donation Database** project is a full-featured SQL database solution for managing blood donors, donations, current inventory, and recipient requests for blood. This project demonstrates practical relational database design tailored for blood bank operations, making it suitable for educational assignments, demonstrations, or as a starting point for developing real-world applications.

---

## Features

- Register and manage donor records and last donation dates
- Track blood inventory (by group and available units)
- Log blood donations and automatically update inventory
- Record and fulfill blood requests from recipients/hospitals
- Search and generate reports for donors, donations, requests, and inventory

---

## Database Schema

**Schema Tables:**
- `Donors`: Donor profile, blood group, last donated date
- `Blood_Inventory`: Blood group, available units, update date
- `Donations`: Donation events, links donor, quantity, and group
- `Recipients`: Blood requests from patients/hospitals

*See `blood_er_diagram.png` for a visualization of table relationships.*

---

## Setup Instructions

1. Install **MySQL** or a compatible SQL database server.
2. Open **MySQL Workbench** (or another SQL client).
3. Copy and run the full setup script (`blood_donation_db.sql`) to:
   - Create the schema and tables
   - Insert sample data
   - Add functional queries and stored procedures

---

