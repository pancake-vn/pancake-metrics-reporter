defmodule MetricsCake.PrometheusAdapterTest do
  use ExUnit.Case

  test "serves the report callback over HTTP" do
    {:ok, server} =
      MetricsCake.PrometheusAdapter.start(
        adapter_port: 0,
        report_callback: fn -> [%{name: "m", value: 1}] end
      )

    {:ok, {_ip, port}} = ThousandIsland.listener_info(server)
    {:ok, socket} = :gen_tcp.connect(~c"127.0.0.1", port, [:binary, active: false])
    :ok = :gen_tcp.send(socket, "GET / HTTP/1.1\r\nhost: x\r\nconnection: close\r\n\r\n")
    {:ok, response} = :gen_tcp.recv(socket, 0, 5_000)

    assert "HTTP/1.1 200" <> _ = response
    assert response =~ ~s("payload":[{"name":"m","value":1}])
  end
end
