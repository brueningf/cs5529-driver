import expect show *
import spi

import ..src.cs5529

/** A simulated CS5529 that always converts to the same $value. */
class FakeSensor extends spi.DeviceBase_:
  value/int
  config/ByteArray := #[0, 0, 0]
  command_/int := 0

  constructor .value:

  close:
  with-reserved-bus [block]: block.call

  transfer data/ByteArray -> none
      --from/int=0
      --to/int=data.size
      --read/bool=false
      --dc/int=0
      --command/int=0
      --address/int=0
      --keep-cs-active/bool=false:
    if read:
      if command_ == 0x94: data.replace 0 config
      else if command_ == 0x96: data.replace 0 #[value >> 8, value & 0xff, 0]
      else: unreachable
    else if data.size == 1:
      command_ = data[0]
      if command_ == 0xc0: config[2] |= 0x08  // Conversion is done.
    else if command_ == 0x84 and data.size == 3:
      config.replace 0 data

main:
  sensor := Cs5529 (FakeSensor 0x8000)
  expect-equals 1.25 sensor.read
  expect-equals 1.5 (sensor.read --vref=3.0)
  expect-equals 0x800000 (sensor.read --raw)
