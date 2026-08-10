# Security by design

Security is a continuous engineering requirement, not an end-stage audit.

## For every material change

- identify assets, actors, and trust boundaries;
- validate untrusted input at system boundaries;
- implement authorization explicitly;
- apply least privilege;
- keep secrets out of source code and logs;
- minimize dependencies and use intentional versions;
- test negative cases and predictable abuse paths;
- enforce browser security policy in the artifact actually served, not only in provider-specific configuration;
- verify material browser policy, authentication, and authorization controls through integration or browser tests where applicable;
- record residual risk and risk-acceptance decisions.

## Web application defaults

Assess and adopt when relevant:

- a restrictive Content Security Policy without unsafe execution exceptions;
- safe handling of outbound links and opener isolation;
- prohibition or narrowly reviewed use of raw HTML injection;
- explicit authentication on protected endpoints;
- authorization at the server boundary, not only in the UI;
- secure cookie, token, CORS, and transport policy.

## Limit

Tests, SAST, and SCA reduce risk. They do not prove a system is secure.
