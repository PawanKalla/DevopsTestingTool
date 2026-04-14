import { LightningElement, track, wire } from 'lwc';
import getReports from '@salesforce/apex/ReportService.getReports';

const columns = [
    { label: 'Name', fieldName: 'Link', type: 'url', 
      typeAttributes: { label: { fieldName: 'Name' }}, sortable: true }
    // { label: 'Description', fieldName: 'Description',  },
    // { label: 'Created Date', fieldName: 'CreatedDate', type: 'date', sortable: true },
    // { label: 'Last Modified Date', fieldName: 'LastModifiedDate', type: 'date', sortable: true }
];

export default class lwcTestingReports extends LightningElement {
    @track reports = [];
    @track error;
    @track columns = columns;
    // @track sortedBy;
    // @track sortedDirection = 'asc';
    // @track searchKey = '';
    // @track pageSize = 10;
    // @track pageNumber = 1;

    @wire(getReports)
    wiredReports({ error, data }) {
        if (data) {
            console.log('line 25--> Data', data);
            this.reports = data.map(report => {
                return {
                    ...report,
                    Link: `/lightning/n/${report.Name}`
                };
            });
            console.log('line 32 -->',this.reports);
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.reports = undefined;
        }
    }

    // handleSearch(event) {
    //     this.searchKey = event.target.value;
    //     this.pageNumber = 1;
    // }

    // handleSort(event) {
    //     this.sortedBy = event.detail.fieldName;
    //     this.sortedDirection = event.detail.sortDirection;
    //     this.pageNumber = 1;
    // }

    // handlePrevious() {
    //     if (this.pageNumber > 1) {
    //         this.pageNumber--;
    //     }
    // }

    // handleNext() {
    //     this.pageNumber++;
    // }

    // get disablePrevious() {
    //     return this.pageNumber === 1;
    // }

    // get disableNext() {
    //     return this.reports.length < this.pageSize;
    // }
}