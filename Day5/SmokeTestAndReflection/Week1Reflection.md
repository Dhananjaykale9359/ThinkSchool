Week 1 Reflection

During the first week, I developed a hands-on backend application using C#, .NET, and ASP.NET Core. This week helped me understand how to build, secure, test, and deploy a backend application while using AI tools as part of the development workflow.

1. What part of this week did AI accelerate the most?

AI accelerated my development and debugging process, particularly during the implementation of authentication, authorization, OpenTelemetry distributed tracing, and database integration.

I also found AI very helpful while implementing the Azure Application Insights assignment. It helped me understand the required NuGet packages, OpenTelemetry configurations, and how to connect application monitoring with Azure Container Apps. It also helped me troubleshoot configuration errors and Docker deployment issues.

Another useful area was analysing API performance using Application Insights and KQL queries. I learned how to analyse endpoint response times, including p50 and p99 values, to understand API performance.

AI also helped me speed up development and testing. However, I always reviewed the generated code, executed the commands, and verified the results instead of blindly accepting suggestions. For example, while implementing the authentication APIs, AI missed the user registration endpoint even though I had requested the required CRUD functionality. I identified this gap and implemented the registration endpoint separately.

2. Where did AI suggest something subtly wrong? How did you catch it?

One important issue occurred while implementing the HTTP diagnostic endpoint. The suggested approach used a server address obtained from the application's hosting configuration. However, in Azure Container Apps, this returned a wildcard address that was not a valid destination for outbound HTTP requests.

As a result, the diagnostic endpoint returned HTTP 500. I investigated the application logs, identified the invalid destination address, and corrected the request to use the appropriate loopback address and port. After rebuilding and redeploying the Docker image, the endpoint returned HTTP 200 OK.

I also noticed the missing user registration endpoint during authentication implementation. These experiences taught me that AI-generated solutions may overlook requirements or make incorrect assumptions about the hosting environment. Testing and reviewing the actual behaviour helped me identify and correct these issues.

3. What competency do you feel weakest in? What is your plan to improve it before Week 2?

I feel that my weakest area is troubleshooting and understanding application behaviour in a cloud production environment. Although I successfully deployed the API to Azure and worked with Application Insights, KQL, and distributed tracing, I still need more practice diagnosing configuration, networking, and performance-related issues independently.

Before Week 2, I plan to revise Azure Container Apps, Docker networking, application monitoring, and distributed tracing. I also want to practise analysing logs and diagnosing failures without depending entirely on AI suggestions.

4. What surprised you about the pace?

I was surprised by how much practical work I completed in just one week, progressing from a basic application to deploying a working API on an actual Azure environment.

I worked on Domain-Driven Design concepts, keeping business logic within the entities, authentication and authorization, database integration, Docker containerization, Azure deployment, Application Insights, and CI pipeline practices. I also learned how to improve test coverage and maintain code quality.

The biggest lesson was that completing development with AI assistance does not mean simply generating code. Continuous testing, debugging, reviewing, and understanding the implementation are equally important. Writing code alone is not the whole development process; maintaining and validating the application are also essential.

Overall, Week 1 improved my technical skills, problem-solving approach, and confidence in backend development. I also learned how to use AI as a development assistant while taking responsibility for reviewing, testing, and validating the final implementation.
