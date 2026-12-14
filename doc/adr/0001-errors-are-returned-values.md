# ADR: Errors are returned values

## Status

ACCEPTED (2026-12-14)

## RACI

| Who | Role | RACI |
| --- | --- | --- |
| Andy Beak | Author and sole engineer | R, A |

## Context

The specification says an action "raises" a rejection or an error. GDScript has no exceptions and no `try`. A script error inside a call aborts that call, logs a message and returns `null`.

## Decision

An action, `given()` and the hooks return `null` or `OK` on success. Any other returned value is an error, and `rejections()` lists the values that are rejections. An error that the engine logs during a call is an error too. The library reads those with a `Logger` (Godot 4.5 or later). A verification is a call to `verify()` or `verify_eq()`.

## Consequences

A law author writes the call so that it returns the application's error code. An application that signals errors only with `push_error()` still works, but its error type is `engine_error` for every error, so shrinking cannot tell two different errors apart. The `Logger` needs Godot 4.5.
