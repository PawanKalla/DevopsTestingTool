public with sharing class OpenAiHandler {
    // private static final String OPENAI_API_KEY = 'YOUR_API_KEY_HERE';
    // public static String getOpenAiResponse(String prompt) {
    //     System.debug('Prompt: ' + prompt);
    //     HttpRequest req = new HttpRequest();
    //     req.setEndpoint('https://api.openai.com/v1/chat/completions');
    //     req.setMethod('POST');
    //     req.setHeader('Content-Type', 'application/json');
    //     req.setHeader('Authorization', 'Bearer ' + OPENAI_API_KEY);
    //     req.setTimeout(3000);
    //     Map<String, Object> requestMap = new Map<String, Object>{
    //     'messages' => new List<Object>{
    //         new Map<String, String>{
    //             'content' => prompt,
    //             'role' => 'user'
    //         }
    //     },
    //     'model' => 'gpt-5'
    //     };
    //     String requestJson = JSON.serialize(requestMap);
    //     req.setBody(requestJson);
    //     System.debug('Request: ' + req.getBody());
    //     Http http = new Http();
    //     HttpResponse res = http.send(req);
    //     System.debug('Response: ' + res.getBody());
    //     if (res.getStatusCode() == 200) {
    //         Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
    //         List<Object> choices = (List<Object>) responseMap.get('choices');
    //         Map<String, Object> choice = (Map<String, Object>) choices[0];
    //         Map<String, Object> message = (Map<String, Object>) choice.get('message');
    //         String summary = (String) message.get('content');
    //         System.debug(summary);
    //         return summary;
    //     } else {
    //         System.debug('Error response: ' + JSON.deserializeUntyped(res.getBody()));
    //         return null;
    //     }
    // }
}
