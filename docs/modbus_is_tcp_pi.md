# modbus_is_tcp_pi

## Name

modbus_is_tcp_pi - check that context uses new platform-independent TCP backend

## Synopsis

```c
int modbus_is_tcp_pi(const modbus_t *ctx, int *result);
```

## Description

The *modbus_is_tcp_pi()* function checks that provided context uses new
platform-independent TCP backend.

## Return value

The function shall return 0 if successful. Otherwise it shall return -1 and set
errno.

The value pointed by *result* is set to nonzero, if provided context uses new
platform-independent TCP backend. Otherwise it is set to 0.

## Errors

- *EINVAL*, if *ctx* or *result* is NULL.

## See also

- [modbus_new_tcp_pi](modbus_new_tcp_pi.md)

## Copyright Notices

This page is added by End 2 End Technologies, LLC.

Copyright (c) End 2 End Technologies, LLC., 2026. All rights reserved.
