import gleam/bit_array
import gleam/erlang/process
import gleam/int
import gleam/io
import network

pub fn main() {
  let port = 6969
  io.println("listen at port " <> int.to_string(port))

  let assert Ok(lsocket) =
    network.new("localhost", port)
    |> network.listen()

  process.spawn(fn() { accepter(lsocket) })
  process.sleep_forever()
}

fn accepter(lsocket: network.LSocket) -> Nil {
  case network.accept(lsocket) {
    Ok(sock) -> {
      process.spawn(fn() { do_recv(sock, <<>>) })
      accepter(lsocket)
    }
    Error(reason) -> {
      echo reason
      io.println("accepter failed")
      Nil
    }
  }
}

fn do_recv(socket: network.Socket, bs: BitArray) -> Nil {
  case network.receive(socket, 0) {
    Ok(packet) -> {
      let assert Ok(result) = bit_array.to_string(packet)
      echo result
      do_recv(socket, bit_array.append(bs, packet))
    }
    Error(error) -> {
      echo error
      let _ = network.close(socket)
      Nil
    }
  }

  Nil
}
