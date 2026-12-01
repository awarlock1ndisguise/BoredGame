# <img src="_frontend/bored game.png" width="60"> BoredGame
![Static Badge](https://img.shields.io/badge/License-MIT-darkviolet)
![Static Badge](https://img.shields.io/badge/Python-3.13.5-yellow)
![Static Badge](https://img.shields.io/badge/Flask-3.1.3-lightgray)
![Static Badge](https://img.shields.io/badge/Microsoft-SQL-darkred)
![Static Badge](https://img.shields.io/badge/Database%20Design-2026-violet)

> Find new boardgames to play with your friends
---
## ✨ Our Website

BoredGames is a board game website where users can search, add and interact with games that exits on our premade database. It was made during Fall semester 2026 for Database Design & Implementations. The Microsoft SQL database is connected with the fronted through Python Flask and Javascript while the UI/UX is designed with HTML, TailwindCSS and a little JavaScript.

---
## 📎 Tech Stack

- Frontend: HTML, Javascript
- Backend: Python, Microsoft SQL Server
- Frameworks: Flask, TailwindCSS
- Library: pytds, fontawesome
-  Software Applications: Git, Sql Server Management Studio (SSMS)

---
## 🎬 Demo

https://github.com/user-attachments/assets/de1984cf-f338-459c-b1b4-3951ee691b69

---
## 🚀 Features

___
## 📁 Project Structure

```
BoredGame/
├── README.md
├── LICENSE                         ## MIT License
├── .gitignore                      ## dependancies
├── _backend/                       ## Backend python connected to the database
│   ├── app.py
│   ├── db.py
│   └── requirements.txt 
├── _frontend/                      ## Frontend of the website 
│   ├── FrontPage.html
│   ├── GameLib.html
│   ├── GameDetails.html
│   ├── favorites.html
│   ├── FilterSearch.js
│   ├── LogIn.js
│   ├── Review.js
│   ├── addGame.js
│   ├── favorites.js
│   ├── gameDetails.js
│   ├── gameUtils.js
│   ├── search.js
│   ├── IMAGES/                       ## Database Game Pictures
│   │   └── GAMES/
│   ├── Jenga.png
│   ├── MooseMaster.png
│   ├── Uno.png
│   └── bored game.png                ## LOGO
└── Database SQL CODE/                ## SQL Database
    ├── CreateTables.sql
    ├── Database.SQL
    ├── Nash_Update.sql
    └── try theo.SQL
```
___

## 🛠️ Set it up

> [!NOTE]
> Microsoft SQL Server is not supported by Apple Laptops such as Silicone and Intel, therefore there would be other steps to take in setting this code up

Required software (check the requirement.txt also for more info) : 
- Python 3.1.3
- Git
- Microsoft SQL Server
- SQL Server management Studio (SSMS)
- VS Code with the Live Server extension

1. Clone the repository
   use the commands in your vs code terminal:
```
git clone https://github.com/awarlock1ndisguise/BoardGame.git
cd BoardGame 
```
2. Set up the database

Open SSMS and connect using Windows Authentication.
Run our final SQL script to create and populate the BoredGames database.
Enable TCP/IP in SQL Server and configure the port.

3. Create and activate the virtual environment command
   ```
    cd backend
    python -m venv .venv
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
    ..venv\Scripts\Activate.ps1
    ```
4. Install the required Python libraries:
   ```
       command: pip install flask flask-cors python-tds python-dotenv
   ```

5. Create a .env file inside the backend folder (if this doesn't work try putting the env file in under the boardgame folder (outside of backend and frontend folder)
   ```
       DB_SERVER=YOUR_SERVER_NAME
    DB_PORT=1433
    DB_NAME=BoredGames
    DB_AUTH=windows
   ```
   Replace YOUR_SERVER_NAME with your own SQL Server hostname or IP address and make sure the port matches your SQL Server configuration.
6. Start the backend
   
   ```
   command: python app.py or python backend/app.py
   ```
7. Start the frontend
   Open frontend/FrontPage.html using Live Server in VS Code. Make sure Live Server is running on port 5500 and keep the backend terminal running while using the website
___

## 👤 Team

Nashitat Ahsan - https://github.com/Nashitat4 </br>
Ana Begaj - https://github.com/awarlock1ndisguise </br>
Theodora Ganac - https://github.com/TheodoraG1 </br>
Moontaha Mian - https://github.com/moontahamian
