--- @name Network
--- @global `zune.net`
--- @summary Low-level async sockets, DNS resolution, and HTTP head parsing.

type __0__ = typeof(nil);

export type NetworkVec = {string | buffer | number};

--- @class
--- @summary A non-blocking network or Unix domain socket.
---
--- ```luau
--- local sock = zune.net.openSocket("ipv4", "stream", "tcp")
--- sock:connectAddress("127.0.0.1", 8080)
--- sock:send("ping")
--- local buf = buffer.create(64)
--- local n = sock:recv(buf)
--- print(buffer.readstring(buf, 0, n))
--- sock:close()
--- ```
type Socket = {
    open: boolean,
    --- Send bytes from `src`, yielding until sent.
    --- @param timeout Optional timeout in seconds. No timeout when omitted.
    --- @return [bytes sent] Number of bytes sent, or `0` on I/O failure or timeout.
    --- @return [error] Error name (such as `"Timeout"`), or `nil` on success.
    send: (self: Socket, src: string | buffer, srcOffset: number?, count: number?, timeout: number?) -> (number, string?),
    --- Send up to 4 buffers, strings, or `{ data, offset, count }` slices in a single write, yielding until sent.
    --- @param timeout Optional timeout in seconds.
    --- @return [bytes sent] Total number of bytes sent, or `0` on I/O failure or timeout.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [Network Error] Throws if `src` contains more than 4 entries.
    sendVec: (self: Socket, src: {string | buffer | NetworkVec}, timeout: number?) -> (number, string?),
    --- Send a datagram to `address:port`, yielding until sent.
    --- @param timeout Optional timeout in seconds.
    --- @return [bytes sent] Number of bytes sent, or `0` on I/O failure or timeout.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [Network Error] Throws `socket has peer` if the socket is already connected.
    --- @throws [Network Error] Throws if `port` is greater than `65535`.
    sendToAddress: (self: Socket, address: string, port: number, src: string | buffer, srcOffset: number?, count: number?, timeout: number?) -> (number, string?),
    --- Send a datagram to the Unix domain socket at `unix`, yielding until sent.
    --- @param timeout Optional timeout in seconds.
    --- @return [bytes sent] Number of bytes sent, or `0` on I/O failure or timeout.
    --- @return [error] Error name on failure, or `nil` on success.
    --- @throws [Network Error] Throws `unix sockets not supported` on platforms without Unix socket support.
    sendToUnix: (self: Socket, unix: string, src: string | buffer, srcOffset: number?, count: number?, timeout: number?) -> (number, string?),
    --- Receive bytes into `dest`, yielding until data arrives.
    --- @param timeout Optional timeout in seconds.
    --- @return [bytes read] Number of bytes read, or `0` on EOF, I/O failure, or timeout.
    --- @return [error] Error name on failure, or `nil` on success.
    recv: (self: Socket, dest: buffer, destOffset: number?, count: number?, timeout: number?) -> (number, string?),
    --- Receive a datagram into `dest`, yielding until data arrives.
    --- @param timeout Optional timeout in seconds.
    --- @return [bytes read] Number of bytes read, or `0` on I/O failure or timeout.
    --- @return [sender] Remote sender address, or `nil` on failure.
    --- @return [error] Error name on failure, or `nil` on success.
    recvFrom: (self: Socket, dest: buffer, destOffset: number?, count: number?, timeout: number?) -> (number, NetworkAddress?, string?),
    --- Accept the next incoming peer connection on this listening socket, yielding until a peer connects.
    --- @param timeout Optional timeout in seconds.
    --- @throws Network Error
    accept: (self: Socket, timeout: number?) -> Socket,
    --- Connect the socket to `address:port`, yielding until connected.
    --- @param timeout Optional timeout in seconds.
    --- @throws [Network Error] Throws if `port` is greater than `65535` or the connection fails.
    connectAddress: (self: Socket, address: string, port: number, timeout: number?) -> (),
    --- Connect the socket to the Unix domain socket at `path`, yielding until connected.
    --- @param timeout Optional timeout in seconds.
    --- @throws Network Error
    connectUnix: (self: Socket, path: string, timeout: number?) -> (),
    --- Mark a bound socket as listening for incoming connections.
    --- @default_param backlog 128
    --- @throws [Network Error] Throws if `backlog` exceeds `2147483647` or the socket is not bound.
    listen: (self: Socket, backlog: number?) -> (),
    --- Bind the socket to `address:port`.
    --- @throws [Network Error] Throws if the socket is already bound or `port` is greater than `65535`.
    bindAddress: (self: Socket, address: string, port: number) -> (),
    --- Bind the socket to the Unix domain socket path `path`.
    --- @throws [Network Error] Throws if the socket is already bound.
    bindUnix: (self: Socket, path: string) -> (),
    --- Enable or disable `SO_REUSEADDR`.
    --- @throws Network Error
    setReuseAddress: (self: Socket, enable: boolean) -> (),
    --- Enable or disable `SO_REUSEPORT`. Has no effect on Windows.
    setReusePort: (self: Socket, enable: boolean) -> (),
    setKeepAlive: (self: Socket, enable: boolean) -> (),
    setNoDelay: (self: Socket, enable: boolean) -> (),
    setSendBufferSize: (self: Socket, size: number) -> (),
    setReceiveBufferSize: (self: Socket, size: number) -> (),
    getSendBufferSize: (self: Socket) -> number,
    getReceiveBufferSize: (self: Socket) -> number,
    --- Shut down the send half, receive half, or both halves of the socket.
    --- @throws [Network Error] Throws if the socket is closed.
    shutdown: (self: Socket, how: "send" | "receive" | "both") -> (),
    --- Close the socket and cancel any pending operations waiting on it.
    --- Calling `close` on an already-closed socket does nothing.
    close: (self: Socket) -> (),
    --- Get the cached address recorded by `connect`, `accept`, or `bind`.
    --- @return [address] Cached socket address, or `nil` when unbound or closed.
    address: (self: Socket) -> NetworkAddress?,
    --- Get the local address bound to this socket from the OS.
    --- @throws [Network Error] Throws if the socket is closed.
    localAddress: (self: Socket) -> NetworkAddress,
    --- Get the remote peer address of this connected socket from the OS.
    --- @throws [Network Error] Throws if the socket is closed.
    --- @throws [Network Error] Throws `NotConnected` if the socket has no peer.
    peerAddress: (self: Socket) -> NetworkAddress,
}

export type NetworkAddress = {
    address: string,
    port: number?,
}

type NetDomain = 
    | "unspec"
    | "ipv4"
    | "ipv6"
    | "unix"

type NetType = 
    | "stream"
    | "dgram"
    | "raw"
    | "seqpacket"
    | "rdm"

type NetProtocol = 
    | "ip"
    | "icmp"
    | "tcp"
    | "udp"
    | "ipv6"
    | "icmpv6"
    | "raw"

type NetworkAddressFamily = {
    RDS: number,
    ROSE: number,
    BRIDGE: number,
    PHONET: number,
    SNA: number,
    FILE: number,
    MPLS: number,
    ROUTE: number,
    WANPIPE: number,
    UNSPEC: number,
    CAIF: number,
    NETROM: number,
    UNIX: number,
    INET: number,
    ATMSVC: number,
    MAX: number,
    NETLINK: number,
    IUCV: number,
    SMC: number,
    INET6: number,
    TIPC: number,
    KEY: number,
    QIPCRTR: number,
    VSOCK: number,
    IPX: number,
    ASH: number,
    IB: number,
    PACKET: number,
    KCM: number,
    DECnet: number,
    RXRPC: number,
    NETBEUI: number,
    NFC: number,
    ALG: number,
    IEEE802154: number,
    ISDN: number,
    XDP: number,
    LOCAL: number,
    BLUETOOTH: number,
    CAN: number,
    LLC: number,
    APPLETALK: number,
    PPPOX: number,
    ATMPVC: number,
    AX25: number,
    ECONET: number,
    IRDA: number,
    SECURITY: number,
    X25: number,
}

type NetworkSocketFlags = {
    DCCP: number,
    RAW: number,
    RDM: number,
    DGRAM: number,
    PACKET: number,
    STREAM: number,
    SEQPACKET: number,
    CLOEXEC: number,
    NONBLOCK: number,
}

type NetworkIPProtocols = {
    COMP: number,
    ICMP: number,
    ESP: number,
    IGMP: number,
    TCP: number,
    ICMPV6: number,
    MTP: number,
    GRE: number,
    SCTP: number,
    MAX: number,
    NONE: number,
    FRAGMENT: number,
    IDP: number,
    UDPLITE: number,
    HOPOPTS: number,
    MH: number,
    BEETPH: number,
    AH: number,
    IPIP: number,
    IPV6: number,
    PIM: number,
    DSTOPTS: number,
    UDP: number,
    DCCP: number,
    RAW: number,
    PUP: number,
    MPLS: number,
    ENCAP: number,
    RSVP: number,
    ROUTING: number,
    EGP: number,
    TP: number,
    IP: number,
}

type NetworkLib = {
    --- Platform address family (`AF_*`) constants.
    ADDRF: NetworkAddressFamily,
    --- Platform socket type (`SOCK_*`) flags.
    SOCK: NetworkSocketFlags,
    --- Platform IP protocol (`IPPROTO_*`) constants.
    IPPROTO: NetworkIPProtocols,

    --- `true` if this build supports Unix domain sockets.
    HAS_UNIX_SOCKETS: boolean,

    --- Open a non-blocking socket and yield until it is ready.
    --- @param domain Address family string name or `ADDRF` constant.
    --- @param type Socket type string name or `SOCK` constant.
    --- @param protocol Protocol string name or `IPPROTO` constant.
    --- @throws [Network Error] Throws if an unknown option name is given.
    openSocket: (domain: number | NetDomain, type: number | NetType, protocol: number | NetProtocol) -> Socket,
    --- Resolve hostname `name` and `port` into a list of socket addresses.
    --- Yields when called from a yieldable coroutine.
    --- @throws [Network Error] Throws if `port` is greater than `65535` or resolution fails.
    getAddressList: (name: string, port: number) -> { NetworkAddress },

    http: {
        --- Parse a single HTTP/1.x request head from `buf` starting at 0-based `offset` for `count` bytes.
        --- @param offset 0-based byte offset in `buf` to start parsing from.
        --- @param count Number of bytes available from `offset`.
        --- @param maxUri Maximum allowed byte length for the request target URI.
        --- @param maxHeaders Maximum allowed number of header lines.
        --- @param maxHeaderSize Maximum allowed byte length of a single header line.
        --- @return [end offset] 0-based byte offset in `buf` immediately after the `\r\n\r\n` terminator (where any request body starts), or `nil` when more bytes are needed or parsing fails.
        --- @return [method] Request method as sent (such as `"GET"`, `"POST"`), or an error message string when `end offset` is `nil` due to a malformed head or exceeded limit.
        --- @return [target] Raw request target URI (path and optional query string, not percent-decoded).
        --- @return [percent encoded] `true` if `target` contains a `%` character.
        --- @return [keep alive] `true` for HTTP/1.1 unless `Connection` is `"close"` (case-insensitive), and always `false` for HTTP/1.0.
        --- @return [headers] Parsed headers with lowercased keys, with duplicate header values joined by `","`.
        --- @return [content length] Parsed `Content-Length` in bytes, or `-1` when absent.
        --- @return [chunked] `true` when `Transfer-Encoding` is `"chunked"` and `Content-Length` is absent.
        parseRequestHead: (
            buf: buffer | string,
            offset: number,
            count: number,
            maxUri: number,
            maxHeaders: number,
            maxHeaderSize: number
        ) -> (number?, string?, string?, boolean?, boolean?, { [string]: string }?, number?, boolean?),
        --- Parse a single HTTP/1.x response head from `buf` starting at 0-based `offset` for `count` bytes.
        --- @param offset 0-based byte offset in `buf` to start parsing from.
        --- @param count Number of bytes available from `offset`.
        --- @param maxHeaders Maximum allowed number of header lines.
        --- @param maxHeaderSize Maximum allowed byte length of a single header line.
        --- @return [end offset] 0-based byte offset in `buf` immediately after the `\r\n\r\n` terminator (where any response body starts), or `nil` when more bytes are needed or parsing fails.
        --- @return [status code] HTTP status code (such as `200`, `404`), or an error message string when `end offset` is `nil` due to a malformed head or exceeded limit.
        --- @return [reason phrase] Status reason phrase (such as `"OK"`), or `nil` when omitted.
        --- @return [headers] Parsed headers with lowercased keys, with duplicate header values joined by `","`.
        --- @return [content length] Parsed `Content-Length` in bytes, or `-1` when absent.
        --- @return [chunked] `true` when `Transfer-Encoding` is `"chunked"` and `Content-Length` is absent.
        parseResponseHead: (
            buf: buffer | string,
            offset: number,
            count: number,
            maxHeaders: number,
            maxHeaderSize: number
        ) -> (number?, (number | string)?, string?, { [string]: string }?, number?, boolean?),
    },
}

return {} :: NetworkLib;
