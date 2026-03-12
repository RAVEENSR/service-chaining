import ballerina/http;
import ballerina/log;

service /hello on new http:Listener(9091) {

    resource function get .(http:Request req) returns http:Response|error {
        string requestId     = req.hasHeader("x-request-id")    ? check req.getHeader("x-request-id")    : "not-provided";
        string correlationId = req.hasHeader("x-correlation-id") ? check req.getHeader("x-correlation-id") : "not-provided";

        log:printInfo("Service B received request",
            path           = "/hello",
            xRequestId     = requestId,
            xCorrelationId = correlationId
        );

        http:Response resp = new;
        resp.setTextPayload(string `Hello from Service B! x-request-id: ${requestId}, x-correlation-id: ${correlationId}`);
        return resp;
    }
}
