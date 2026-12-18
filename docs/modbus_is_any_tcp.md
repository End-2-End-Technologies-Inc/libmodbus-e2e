# modbus_is_any_tcp

## Name

modbus_is_tcp - check that context uses one of TCP backends

## Synopsis

```c
int modbus_is_any_tcp(const modbus_t *ctx, int *result);
```

## Description

The *modbus_is_any_tcp()* function checks that provided context uses one of
TCP backends.

## Return value

The function shall return 0 if successful. Otherwise it shall return -1 and set
errno.

The value pointed by *result* is set to nonzero, if provided context uses one of
TCP backends. Otherwise it is set to 0.

## Errors

- *EINVAL*, if *ctx* or *result* is NULL.

## See also

- [modbus_new_tcp](modbus_new_tcp.md)
- [modbus_new_tcp_pi](modbus_new_tcp_pi.md)

## Copyright Notices

This page is added by End 2 End Technologies, LLC.

Copyright (c) End 2 End Technologies, LLC., 2026. All rights reserved.
