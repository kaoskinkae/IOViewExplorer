import Foundation
precondition(HardwareAudit.label("Apple M1 Pro",arm:true)=="Apple-M1-Pro-ARM64")
precondition(HardwareAudit.label("Intel(R) Core",arm:false)=="Intel")
let out = URL(fileURLWithPath:CommandLine.arguments[1])
print(try HardwareAudit.export(to:out,privateMode:CommandLine.arguments.contains("--limited")))
