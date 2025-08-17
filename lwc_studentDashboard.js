import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getEngagementMetrics from '@salesforce/apex/StudentEngagementController.getEngagementMetrics';
import getRecentCommunications from '@salesforce/apex/StudentEngagementController.getRecentCommunications';

const FIELDS = ['Student__c.First_Name__c', 'Student__c.Last_Name__c', 'Student__c.Email__c', 'Student__c.Program__c', 'Student__c.Engagement_Score__c'];

export default class StudentDashboard extends LightningElement {
    @api recordId;
    @track student;
    @track engagementData;
    @track communicationLogs;
    @track error;
    @track isLoading = true;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredStudent({ error, data }) {
        if (data) {
            this.student = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.student = undefined;
        }
        this.isLoading = false;
    }

    connectedCallback() {
        this.loadEngagementData();
        this.loadCommunicationLogs();
    }

    loadEngagementData() {
        getEngagementMetrics({ studentId: this.recordId })
            .then(result => {
                this.engagementData = result;
                this.error = undefined;
            })
            .catch(error => {
                this.error = error.body.message;
                this.engagementData = undefined;
            });
    }

    loadCommunicationLogs() {
        getRecentCommunications({ studentId: this.recordId })
            .then(result => {
                this.communicationLogs = result;
                this.error = undefined;
            })
            .catch(error => {
                this.error = error.body.message;
                this.communicationLogs = undefined;
            });
    }

    get studentName() {
        return this.student ? `${this.student.fields.First_Name__c.value} ${this.student.fields.Last_Name__c.value}` : '';
    }

    get engagementScore() {
        return this.student ? this.student.fields.Engagement_Score__c.value : 0;
    }

    get engagementColor() {
        const score = this.engagementScore;
        if (score >= 80) return 'slds-text-color_success';
        if (score >= 60) return 'slds-text-color_warning';
        return 'slds-text-color_error';
    }
}