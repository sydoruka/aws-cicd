from django.http import JsonResponse
from django.db import connections, OperationalError
import logging

from core.db_credentials import get_db_credentials

logger = logging.getLogger(__name__)


def _select_one():
    with connections['postgre'].cursor() as cursor:
        cursor.execute("SELECT 1")
        return cursor.fetchone()


def _refresh_credentials():
    """Re-read the secret after a failed login (e.g. the password was rotated)."""
    conn = connections['postgre']
    conn.close()
    user, password = get_db_credentials()
    conn.settings_dict['USER'] = user
    conn.settings_dict['PASSWORD'] = password


def test_connection(request):
    try:
        try:
            row = _select_one()
        except OperationalError:
            logger.warning("Postgres login failed, re-reading credentials and retrying")
            _refresh_credentials()
            row = _select_one()

        if row and row[0] == 1:
            return JsonResponse({'message': 'Connection to Backend RDS is successful!'})
        logger.error("Database query returned unexpected result")
        return JsonResponse({'error': 'Database query failed'}, status=500)
    except Exception as e:
        # Details go to the logs only, not to the public response
        logger.error(f"Database connection failed: {str(e)}")
        return JsonResponse({'error': 'Database connection failed'}, status=500)