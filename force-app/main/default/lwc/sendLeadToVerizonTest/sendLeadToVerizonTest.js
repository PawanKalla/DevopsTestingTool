import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getContacts from '@salesforce/apex/AccountDetailController.getContacts';

export default class sendLeadToVerizon extends LightningElement {
    @api recordId;
    @track contactOptions = [];
    @track selectedContactId;

    @wire(getRecord, { recordId: '$recordId', fields: ['Account.Name'] })
    account;

    @wire(getContacts, { accountId: '$recordId' })
    wiredContacts({ error, data }) {
        if (data) {
            this.contactOptions = data.map(contact => {
                return { label: contact.Name, value: contact.Id };
            });

             if (this.contactOptions.length > 0) {
                this.selectedContactId = this.contactOptions[0].value;
            }
        } else if (error) {
            this.contactOptions = [];
            console.error(error);
        }
    }

    handleContactChange(event) {
        this.selectedContactId = event.detail.value;
    }
}