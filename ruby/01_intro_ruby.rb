#!/usr/bin/env ruby

puts "== 1. Variables y tipos =="
offset   = 512                 # entero
nombre   = "vulnserver-dks"    # cadena
activo   = true                # booleano
ret_addr = 0x08049450          # hexadecimal
puts "offset=#{offset}  nombre=#{nombre}  ret=0x#{ret_addr.to_s(16)}  activo=#{activo}"

puts "\n== 2. Cadenas y bytes (clave para exploits) =="
relleno = "A" * offset                 # repetir un caracter
puts "longitud del relleno: #{relleno.length}"

# empaquetar un entero en 4 bytes little-endian: equivalente a struct.pack('<I') de Python
eip = [ret_addr].pack("V")
puts "EIP empaquetado (hex): #{eip.unpack1('H*')}"   # -> 5094 0408
nops = "\x90" * 16
puts "NOPs: #{nops.length} bytes de 0x90"

puts "\n== 3. Arrays y hashes =="
pasos = ["deteccion", "offset", "jmp esp", "nops", "shellcode"]
pasos.each_with_index { |p, i| puts "  paso #{i + 1}: #{p}" }   # bloque { }
objetivo = { "Offset" => 512, "Ret" => 0x08049450, "Nops" => 16 }
puts "Ret del objetivo: 0x#{objetivo['Ret'].to_s(16)}"

puts "\n== 4. Metodos y bloques (do..end) =="
def construir_payload(offset, ret, nops, shellcode)
  ("A" * offset).b + [ret].pack("V") + ("\x90" * nops).b + shellcode
end
sc = ("\xcc" * 4).b   # shellcode de ejemplo (int3)
payload = construir_payload(512, 0x08049450, 16, sc)
puts "payload de ejemplo: #{payload.length} bytes"

3.times do |n|   # bloque do..end
  puts "  intento #{n + 1}..."
end

puts "\n== 5. Clases y herencia (asi se define un modulo MSF) =="
# En Metasploit:  class MetasploitModule < Msf::Exploit::Remote
class Exploit
  def initialize(nombre)
    @nombre = nombre           # @variable de instancia
  end

  def info
    "Exploit para #{@nombre}"
  end
end

class ExploitTCP < Exploit     # herencia con <
  def lanzar(host, port)
    "[*] #{info} -> #{host}:#{port}"
  end
end

e = ExploitTCP.new("vulnserver-dks")
puts e.lanzar("127.0.0.1", 9999)

puts "\n== 6. Simbolos y la sintaxis tipica de MSF =="
# Los modulos usan muchos simbolos (:nombre) y hashes anidados.
info = {
  'Name'    => 'vulnserver-dks TRUN BOF',
  'Arch'    => :x86,
  'Targets' => [ ['Linux x86', { 'Offset' => 512, 'Ret' => 0x08049450 }] ]
}
puts "Modulo: #{info['Name']} (#{info['Arch']})"
puts "Primer target: #{info['Targets'][0][0]}"

puts "\n[OK] Si ves esto, ya sabes leer y escribir un modulo de Metasploit."
