# modbus_is_tcpv4_only

## Name

modbus_is_tcpv4_only - check that context uses legacy IPv4 only TCP backend

## Synopsis

```c
int modbus_is_tcpv4_only(const modbus_t *ctx, int *result);
```

## Description

The *modbus_is_tcpv4_only()* function checks that provided context uses legacy
IPv4 only TCP backend.

## Return value

The function shall return 0 if successful. Otherwise it shall return -1 and set
errno.

The value pointed by *result* is set to nonzero, if provided context uses legacy
IPv4 only TCP backend. Otherwise it is set to 0.

## Errors

- *EINVAL*, if *ctx* or *result* is NULL.

## See also

- [modbus_new_tcp](modbus_new_tcp.md)

## Copyright Notices

This page is added by End 2 End Technologies, LLC.

Copyright (c) End 2 End Technologies, LLC., 2026. All rights reserved.
