import { LightningElement, api, wire } from 'lwc';
import getTimeline from '@salesforce/apex/CaseTimelineController.getTimeline';

export default class CaseTimeline extends LightningElement {
    @api recordId;
    events = [];
    errorMessage = '';
    isLoaded = false;

    @wire(getTimeline, { caseId: '$recordId' })
    wireTimeline({ data, error }) {
        this.isLoaded = true;
        if (data) {
            this.events = data;
            this.errorMessage = '';
        } else if (error) {
            this.events = [];
            this.errorMessage = this.reduceError(error);
        }
    }

    get hasError() {
        return !!this.errorMessage;
    }

    get isEmpty() {
        return this.isLoaded && !this.errorMessage && this.events.length === 0;
    }

    reduceError(error) {
        if (!error) return 'Unknown error';
        if (Array.isArray(error.body)) {
            return error.body.map((e) => e.message).filter(Boolean).join(', ');
        }
        if (error.body && typeof error.body.message === 'string') {
            return error.body.message;
        }
        if (typeof error.message === 'string') {
            return error.message;
        }
        return JSON.stringify(error);
    }
}
