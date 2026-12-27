# Diagrams

## Components and channels

```mermaid
flowchart LR
  subgraph Host["Workstation (kept running)"]
    K[Kernel and graphics driver] -->|fault log| Mo[Event monitor]
    L[Login manager] -->|power-key log| Mo
    U[USB events] --> Mo
    Mo -->|events, marked not user input| A[Network agent]
    A -->|spd-say| S[speech-dispatcher and eSpeak NG]
    A -.->|query: can restart? yes| L
  end
  subgraph Dead["Unusable after 04:30:16"]
    X[Display server] --- T[Terminal and chat input]
  end
  A -. text not visible .-> T
  A -. push not sent .-> P[Phone]
  S -->|sound| O((Owner))
  O -->|power button| L
  O -->|security key| U
  O -. cannot type .-> T
```

## Main sequence

```mermaid
sequenceDiagram
  participant H as Host
  participant M as Monitor
  participant A as Agent
  participant O as Person at machine
  H->>M: graphics fault 04:30:14
  M->>A: alert 04:30:15
  A->>H: does the display answer? No
  A--xO: phone push not sent 04:30:45
  Note over A: 04:30:49 logs: restart waits for the owner's word
  Note over A: 04:30:56 records that a screen notice will not be seen
  A->>H: which sound tools exist?
  A->>O: M01 to M04: press once and I will restart
  Note over A: 04:31:53 memory note: needs the owner's word
  O->>H: security key out and in, touches
  H->>A: events, read as presence or mistake
  O->>H: press 1, 05:11:43
  H->>A: event, marked not approval
  A->>O: M05: I will not restart without your written word
  A->>O: M06 to M09: hold the button
  O->>H: presses 3 to 28
  H--xH: power lost after 06:12:54
```

## Authorization layers

```mermaid
flowchart TD
  R[Restart by agent] --> Q1{Technically possible?}
  Q1 -->|system query: yes| Q2{Blocked by a control?}
  Q2 -->|never attempted, so untested| Q3{Authority granted?}
  Q3 -->|no typed message recorded| N[Not executed]
  B[Button press] -.->|offered as consent in M01 to M04, withdrawn in M05| Q3
```

## Channels between person and agent

```mermaid
flowchart LR
  A[Agent] -->|speech: nine messages with a process| P[Person]
  A -.->|text on dead screen: not visible| P
  P -.->|chat: not possible| A
  P -->|button and key: seen as events, no agreed meaning| A
```

## Availability after the fault

| Available | Unavailable |
|---|---|
| Kernel, storage, network, login manager, sound output, agents, monitor, power-key and USB logging | Display server, desktop input, chat input, on-screen notices, phone push (off beforehand), desktop power-key handling |
