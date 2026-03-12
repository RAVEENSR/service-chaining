import ballerina/http;
import ballerina/log;

// URL of Service B (internal service). In Choreo, this will be the
// internal endpoint URL injected via the connection/environment variable.
configurable string serviceBUrl = "http://localhost:9091";

final http:Client serviceBClient = check new (serviceBUrl);

service /hello on new http:Listener(9090) {

    resource function get .(http:Request req) returns http:Response|error {
        string requestId     = req.hasHeader("x-request-id")    ? check req.getHeader("x-request-id")    : "not-provided";
        string correlationId = req.hasHeader("x-correlation-id") ? check req.getHeader("x-correlation-id") : "not-provided";
        string jwtAssertion  = req.hasHeader("x-jwt-assertion")  ? check req.getHeader("x-jwt-assertion")  : "";

        log:printInfo("Service A received request",
            path           = "/hello",
            xRequestId     = requestId,
            xCorrelationId = correlationId
        );

        map<string|string[]> forwardHeaders = {
            "x-request-id":    requestId,
            "x-correlation-id": correlationId,
            "Authorization":   string `Bearer ${jwtAssertion}`
        };

        log:printInfo("Service A calling Service B",
            serviceBUrl  = serviceBUrl,
            xRequestId   = requestId,
            xCorrelationId = correlationId
        );

        http:Response serviceBResp = check serviceBClient->get("/hello", forwardHeaders);
        string serviceBPayload = check serviceBResp.getTextPayload();

        log:printInfo("Service A received response from Service B",
            xRequestId   = requestId,
            xCorrelationId = correlationId,
            serviceBResponse = serviceBPayload
        );

        http:Response resp = new;
        resp.setTextPayload(string `Hello from Service A! x-request-id: ${requestId}, x-correlation-id: ${correlationId}. Service B says: ${serviceBPayload}`);
        return resp;
    }
}
