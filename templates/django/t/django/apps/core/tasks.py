from celery import shared_task
from django.conf import settings
from django.core.mail import send_mail


@shared_task(bind=True, max_retries=3)
def send_email_task(self, subject, message, recipient_list, from_email=None):
    try:
        send_mail(
            subject,
            message,
            from_email or settings.DEFAULT_FROM_EMAIL,
            recipient_list,
            fail_silently=False,
        )
        return f"Email sent to {recipient_list}"
    except Exception as exc:
        raise self.retry(exc=exc, countdown=60) from exc


@shared_task
def sample_task(name):
    return f"Hello, {name}!"


@shared_task(bind=True)
def long_running_task(self, duration=10):
    import time

    for i in range(duration):
        time.sleep(1)
        self.update_state(state="PROGRESS", meta={"current": i + 1, "total": duration})
    return {"status": "completed", "result": duration}
