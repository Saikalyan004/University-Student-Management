import pytest
from app import create_app, db
from app.models.student import Student
from app.models.engagement import EngagementLog
from config import TestConfig

class TestStudentModel:
    @pytest.fixture
    def test_app(self):
        app = create_app(TestConfig)
        with app.app_context():
            db.create_all()
            yield app
            db.session.remove()
            db.drop_all()

    @pytest.fixture
    def test_client(self, test_app):
        return test_app.test_client()

    def test_student_creation(self, test_app):
        with test_app.app_context():
            student = Student(
                student_id='ST123456',
                first_name='John',
                last_name='Doe',
                email='john.doe@example.com',
                phone='123-456-7890',
                academic_status='Active'
            )
            db.session.add(student)
            db.session.commit()
            saved_student = Student.query.filter_by(student_id='ST123456').first()
            assert saved_student is not None
            assert saved_student.first_name == 'John'
            assert saved_student.email == 'john.doe@example.com'

    def test_engagement_calculation(self, test_app):
        with test_app.app_context():
            student = Student(
                student_id='ST123456',
                first_name='John',
                last_name='Doe',
                email='john.doe@example.com',
                academic_status='Active'
            )
            db.session.add(student)
            db.session.commit()

            logs = [
                EngagementLog(student_id=student.id, engagement_type='Class Participation', score=85),
                EngagementLog(student_id=student.id, engagement_type='Assignment Submission', score=75)
            ]
            db.session.add_all(logs)
            db.session.commit()

            from app.services.engagement_service import calculate_engagement_score
            calculate_engagement_score(student.id)

            updated_student = Student.query.get(student.id)
            assert updated_student.engagement_score == 80.0
