import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import sendLeadToFFC from '@salesforce/apex/LeadIntegrationController_Standalone.sendLeadToFFC';

export default class SendToFFCAction extends LightningElement {
    @api recordId;
    @track isLoading = false;

    @api invoke() {
        if (this.recordId && !this.isLoading) {
            this.sendLead();
        }
    }

    sendLead() {
        this.isLoading = true;

        sendLeadToFFC({ leadId: this.recordId })
            .then(result => {
                this.isLoading = false;

                if (result?.success) {
                    this.showToast('Success', result.message, 'success');
                    
                    setTimeout(() => {
                        window.location.reload();
                    }, 1500);
                } else {
                    this.showToast('Error', result?.message || 'Failed to send Lead to FFC', 'error');
                }
            })
            .catch(error => {
                this.isLoading = false;

                let msg = 'An unexpected error occurred';
                if (error?.body?.message) msg = error.body.message;

                this.showToast('Error', msg, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}