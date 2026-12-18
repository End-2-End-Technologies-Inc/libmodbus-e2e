# modbus_is_rtu

## Name

modbus_is_rtu - check that context uses RTU backend

## Synopsis

```c
int modbus_is_rtu(const modbus_t *ctx, int *result);
```

## Description

The *modbus_is_rtu()* function checks that provided context uses RTU backend.

## Return value

The function shall return 0 if successful. Otherwise it shall return -1 and set
errno.

The value pointed by *result* is set to nonzero, if provided context uses
RTU backend. Otherwise it is set to 0.

## Errors

- *EINVAL*, if *ctx* or *result* is NULL.

## See also

- [modbus_new_rtu](modbus_new_rtu.md)

## Copyright Notices

This page is added by End 2 End Technologies, LLC.

Copyright (c) End 2 End Technologies, LLC., 2026. All rights reserved.
