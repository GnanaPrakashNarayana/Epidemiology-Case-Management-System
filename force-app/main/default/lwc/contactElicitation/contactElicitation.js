import { LightningElement, api, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getContacts from '@salesforce/apex/ContactTracingController.getContacts';
import addContact from '@salesforce/apex/ContactTracingController.addContact';
import markNotified from '@salesforce/apex/ContactTracingController.markNotified';

const COLUMNS = [
    { label: 'Name', fieldName: 'Full_Name__c', type: 'text' },
    { label: 'Relationship', fieldName: 'Relationship__c', type: 'text' },
    { label: 'Exposure Date', fieldName: 'Exposure_Date__c', type: 'date-local' },
    { label: 'Notified', fieldName: 'Notified__c', type: 'boolean' },
    { label: 'Phone', fieldName: 'Phone__c', type: 'phone' },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [{ label: 'Mark Notified', name: 'markNotified' }]
        }
    }
];

const RELATIONSHIP_OPTIONS = [
    { label: 'Family', value: 'Family' },
    { label: 'Coworker', value: 'Coworker' },
    { label: 'Healthcare', value: 'Healthcare' },
    { label: 'Other', value: 'Other' }
];

const EMPTY_FORM = {
    fullName: '',
    relationship: '',
    exposureDate: '',
    phone: ''
};

export default class ContactElicitation extends LightningElement {
    @api recordId;

    columns = COLUMNS;
    relationshipOptions = RELATIONSHIP_OPTIONS;

    form = { ...EMPTY_FORM };
    contacts = [];
    wiredContacts;
    errorMessage = '';
    isAdding = false;

    @wire(getContacts, { caseId: '$recordId' })
    wireContactsHandler(result) {
        this.wiredContacts = result;
        if (result.data) {
            this.contacts = result.data;
            this.errorMessage = '';
        } else if (result.error) {
            this.contacts = [];
            this.errorMessage = this.reduceError(result.error);
        }
    }

    get hasError() {
        return !!this.errorMessage;
    }

    handleInputChange(event) {
        const field = event.target.dataset.field;
        this.form = { ...this.form, [field]: event.target.value };
    }

    async handleAdd() {
        if (!this.validateForm()) {
            return;
        }
        this.isAdding = true;
        try {
            await addContact({
                caseId: this.recordId,
                fullName: this.form.fullName,
                relationship: this.form.relationship,
                exposureDate: this.form.exposureDate || null,
                phone: this.form.phone || null
            });
            this.form = { ...EMPTY_FORM };
            await refreshApex(this.wiredContacts);
            this.toast('Success', 'Contact added', 'success');
        } catch (error) {
            this.toast('Error adding contact', this.reduceError(error), 'error');
        } finally {
            this.isAdding = false;
        }
    }

    async handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        if (actionName !== 'markNotified') {
            return;
        }
        if (row.Notified__c) {
            this.toast('Already notified', `${row.Full_Name__c} is already marked`, 'info');
            return;
        }
        try {
            await markNotified({ contactId: row.Id });
            await refreshApex(this.wiredContacts);
            this.toast('Success', `Marked ${row.Full_Name__c} as notified`, 'success');
        } catch (error) {
            this.toast('Error updating contact', this.reduceError(error), 'error');
        }
    }

    validateForm() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        let valid = true;
        inputs.forEach((input) => {
            if (!input.checkValidity()) {
                input.reportValidity();
                valid = false;
            }
        });
        return valid;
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

    toast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}
