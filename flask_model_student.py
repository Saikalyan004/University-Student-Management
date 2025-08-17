from app import db
from datetime import datetime

class Student(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    student_id = db.Column(db.String(10), index=True, unique=True)
    salesforce_id = db.Column(db.String(18), unique=True)
    first_name = db.Column(db.String(64))
    last_name = db.Column(db.String(64))
    email = db.Column(db.String(120), index=True, unique=True)
    phone = db.Column(db.String(20))
    enrollment_date = db.Column(db.Date)
    program_id = db.Column(db.Integer, db.ForeignKey('program.id'))
    academic_status = db.Column(db.String(20))
    engagement_score = db.Column(db.Float, default=0.0)
    last_sync = db.Column(db.DateTime, default=datetime.utcnow)
    created_at = db.Column(db.DateTime, default=datetime.utcnow)
    updated_at = db.Column(db.DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    program = db.relationship('Program', backref='students')
    enrollments = db.relationship('Enrollment', backref='student')

    def __repr__(self):
        return f'<Student {self.student_id}>'

    def to_dict(self):
        return {
            'id': self.id,
            'student_id': self.student_id,
            'first_name': self.first_name,
            'last_name': self.last_name,
            'email': self.email,
            'phone': self.phone,
            'academic_status': self.academic_status,
            'engagement_score': self.engagement_score
        }
