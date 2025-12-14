from dotenv import load_dotenv
import os
from fastapi import FastAPI
import mysql.connector


load_dotenv()

app= FastAPI()


#sql connect
def get_db():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME")
    )





#post-payroll endpoint
@app.post("/update-payroll/{month}")
def payroll(month: str):
    db = get_db()
    cursor=db.cursor()
    cursor.callproc("monthly_payroll",[month])
    db.commit()
    return {"status":f"Payroll updated for month:{month}"}


#get-payslip endpoint
@app.get("/payslip/{emp_id}/{month}")
def payslip(emp_id:int,month:str):
    db = get_db()
    cursor=db.cursor(dictionary=True)
    cursor.execute(
        "select * from payroll where emp_id=%s and pay_month=%s",(emp_id,month)
    )
    return cursor.fetchone()




#get-attendance 
@app.get("/attendance/{emp_id}")
def attendance(emp_id:int):
    db = get_db()
    cursor=db.cursor(dictionary=True)
    cursor.execute(
        "select * from attendance where emp_id=%s",(emp_id,)
    )
    return cursor.fetchall()


#get-employee info
@app.get("/employee-info/{emp_id}")
def emp_info(emp_id:int):
    db = get_db()
    cursor=db.cursor(dictionary=True)
    cursor.execute("select * from employee where emp_id=%s",(emp_id,))
    return cursor.fetchone()

