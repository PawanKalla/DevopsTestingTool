public with sharing class ReportService {
    @AuraEnabled(cacheable=true)
    public static List<tabDefinition> getReports() {
        //String searchKeyCondition = String.isEmpty(searchKey) ? '' : ' AND Name LIKE \'%' + String.escapeSingleQuotes(searchKey) + '%\'';
        // String orderBy = String.isEmpty(sortedBy) ? 'CreatedDate' : sortedBy;
        // String direction = String.isEmpty(sortedDirection) ? 'ASC' : sortedDirection;
        // Integer offset = (pageNumber - 1) * pageSize;

        String query = 'SELECT Id, Name,isCustom,url FROM TabDefinition WHERE ISCustom =' + true ;
                    //    'WHERE IsDeleted = FALSE' +
                    //    ' ORDER BY ' + orderBy + ' ' + direction +
                    //    ' LIMIT ' + pageSize + ' OFFSET ' + offset;

        List<tabDefinition> tabList = new List<tabDefinition>();
        for (TabDefinition tabs : Database.query(query)) {
            tabList.add(tabs);
        }
        return tabList;
    }

    // public class ReportWrapper {
    //     @AuraEnabled public String Id;
    //     @AuraEnabled public String Name;
    //     @AuraEnabled public String Description;
    //     @AuraEnabled public DateTime CreatedDate;
    //     @AuraEnabled public DateTime LastModifiedDate;

    //     public ReportWrapper(Report report) {
    //         this.Id = report.Id;
    //         this.Name = report.Name;
    //         this.Description = report.Description;
    //         this.CreatedDate = report.CreatedDate;
    //         this.LastModifiedDate = report.LastModifiedDate;
    //     }
    //}
}