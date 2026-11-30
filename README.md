# 네트워크보안 실습 환경 설정

원본 [network_TermProject](https://github.com/jihuns22/network_TermProject)의 VM 배치와 게이트웨이 경보 서버를 바탕으로 구성했다. Windows는 DB와 경보 서버 연결을 확인하고, Kali는 격리 외부망의 게이트웨이 도달성을 확인한다. DNS 터널 송수신 및 데이터 복원은 이 저장소의 실행 범위에서 제외했다.

|VM|예시 IP|실행 전 준비|
|---|---|---|
|Gateway, Ubuntu 16.04|내부 192.168.70.154 / 외부 NIC 주소 별도 확인|내부·외부 NIC, Python 3.5, 차단 시 iptables|
|Windows 10|192.168.70.143|내부 NIC, Windows PowerShell 5|
|Kali|192.168.70.136|외부 NIC, ip, ping|
|CustomerDB|192.168.70.153|기존 PostgreSQL 실습 서버와 forward.py|

## 1. 주소 설정

세 VM에 저장소를 복사하거나 클론하고 저장소 루트에서 작업한다. Linux에서는 `cp -n .env.example .env`, Windows PowerShell에서는 처음 한 번 `Copy-Item .env.example .env`를 실행한다. 한 대에서 완성한 주소 파일을 나머지 두 대에 복사해도 된다. Linux에서 편집할 때는 `nano .env`를 사용한다. Linux로 복사할 때 줄 끝은 LF로 저장한다. 빈칸 없이 KEY=VALUE 형태로 작성한다.

Linux의 `ip -4 addr`, Windows의 `ipconfig`에서 실제 주소를 확인해 네 VM의 IP와 두 포트를 입력한다. 예를 들어 DB VM의 주소가 192.168.70.153이면 DB_SERVER_IP에 그 값을 쓴다. .env는 스크립트의 접속·수신 주소를 지정하며 VM의 NIC 주소 설정은 VMware와 각 OS에서 한다.

## 2. 게이트웨이 시작

Ubuntu에서 `sh gateway.sh`를 실행하고 터미널을 열어 둔다. 기본 모드에서는 실제 방화벽을 변경하지 않고 동작을 gateway.log에 기록한다. 내부 IP에만 바인딩하므로 주소 할당을 먼저 확인한다. 기존 차단 서비스가 같은 포트를 사용하면 둘 중 하나만 실행한다. 경보 POST는 DB, 게이트웨이 내부 주소 및 루프백에서 수락한다.

기존 DB 프로젝트의 ubuntu-db/.env에서도 GATEWAY_IP와 GATEWAY_PORT를 맞추고 ALERT_PATH=/alerts로 설정한다. DB 전송기가 HT_SHARED_KEY를 사용하면 같은 키 한 줄을 게이트웨이에만 .gateway-secret 파일로 저장하고 `chmod 600 .gateway-secret`을 실행한다. 키는 Windows·Kali에 배포하지 않는다. 주소나 키를 변경하면 관련 프로세스를 재시작한다.

## 3. VM별 확인

Windows PowerShell에서 `powershell -NoProfile -ExecutionPolicy Bypass -File .\windows.ps1`을 실행한다. ClientIPPresent와 DatabaseTCP가 True이고 /health 응답에 ok=True, dry_run=True가 표시되면 내부 주소, DB TCP 연결, 게이트웨이 HTTP 응답을 각각 확인한 것이다. DB 인증과 경보 전달은 별도로 확인한다.

Kali에서 `sh kali.sh`를 실행한다. 자신의 외부망 IP, 게이트웨이 외부 NIC까지의 경로, ping 응답을 순서대로 확인한다. ICMP 차단 환경에서는 ping이 실패할 수 있다.

DB에서 기존 forward.py를 실행한 상태로 실습 DB의 미끼행을 조회하고 게이트웨이에서 `tail -f gateway.log`로 해당 고객번호와 클라이언트 IP를 대조한다. Windows와 DB가 같은 서브넷이면 두 장치 사이의 직접 DB 트래픽은 게이트웨이를 경유하지 않는다. 게이트웨이 차단 결과는 게이트웨이로 향하거나 경유하는 연결에서 확인한다.

실제 iptables 차단을 적용하려면 기본 실행을 Ctrl+C로 종료한 뒤 `sudo sh gateway.sh enforce`를 실행한다. 이 모드의 기본 기록 위치는 /var/log/honeytoken_block.log다. dnsmasq와 선택 구성인 Suricata는 기존 게이트웨이 설정을 사용한다.

현재 설정에서 Kali는 게이트웨이 192.168.70.154로 연결을 점검한다. 별도 외부 NIC를 사용하면 GATEWAY_EXT_IP에 Kali에서 접근 가능한 해당 NIC 주소를 지정한다.
