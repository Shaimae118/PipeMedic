from datetime import datetime

from airflow.sdk import dag, task


@dag(
    dag_id="hello_pipemedic",          # the name shown in the UI
    schedule=None,                     # runs only when you click "Trigger"
    start_date=datetime(2026, 12, 30),
    catchup=False,                     # don't run for past dates
    tags=["test"],
)
def hello_pipemedic():

    @task
    def say_hello():
        print("Hello from PipeMedic!")
        return "hello"                 # passed to the next task

    @task
    def say_done(message: str):
        print(f"Previous task said: {message}. The chain works!")

    say_done(say_hello())              # say_hello runs first, then say_done


hello_pipemedic()