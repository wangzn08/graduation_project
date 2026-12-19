# 作用：对当前实验的 Vivado 任务排队。调用脚本通过 source 继承锁。
# 迭代：旧版复现实验和 1008 位实验共用文件描述符，嵌套调用时复用已有的锁。
lock_file="${TMPDIR:-/tmp}/hqc-vivado-$UID.lock"
if ! [[ /proc/$$/fd/9 -ef "$lock_file" ]]; then
    exec 9>"$lock_file"
fi
flock 9
while pgrep -x vivado >/dev/null || ! awk '/MemAvailable/ {ok=($2>=8388608)} END{exit !ok}' /proc/meminfo; do
    sleep 15
done
