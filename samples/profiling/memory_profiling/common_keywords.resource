*** Variables ***
${MEMORY_ADDRESS}       0[xX][0-9a-fA-F]+

*** Keywords ***
Wait For Counter
	[Arguments]		${value}
	# Shell echo of the config commands shares the UART with the traces and
	# may get interleaved with the start of the next trace line
	Wait For Line On Uart	counter (${value}; 0)

Wait For Memory Event On Uart
	Wait For Line On Uart	zpl_memory_event stack \\(${MEMORY_ADDRESS}\\) \\d+B \\d+B ${MEMORY_ADDRESS}     treatAsRegex=true
	Wait For Line On Uart	zpl_memory_event heap \\(${MEMORY_ADDRESS}\\) \\d+B \\d+B ${MEMORY_ADDRESS}      treatAsRegex=true
	Wait For Line On Uart	zpl_memory_event k_heap \\(${MEMORY_ADDRESS}\\) \\d+B \\d+B ${MEMORY_ADDRESS}    treatAsRegex=true
	Wait For Line On Uart	zpl_memory_event mem_slab \\(${MEMORY_ADDRESS}\\) \\d+B \\d+B ${MEMORY_ADDRESS}  treatAsRegex=true

Test Runtime Config
	Wait For Line On Uart  Booting Zephyr OS
	Change Memory Usage Config  disable
	Wait For Counter	5
	Wait For Counter	4
	Change Memory Usage Config  enable
	Wait For Counter	3
	Wait For Memory Event On Uart
	Wait For Counter	2
	Change Memory Usage Config  disable
	Wait For Counter	1
	Wait For Counter	0
	Run Keyword And Expect Error  *Terminal tester failed*  Wait For Line On Uart  zpl_memory_event  timeout=2
	Change Memory Usage Config  disable
	Change Memory Usage Config  disable
	Run Keyword And Expect Error  *Terminal tester failed*  Wait For Line On Uart  zpl_memory_event  timeout=2
	Change Memory Usage Config  enable
	Sleep  2s
	Wait For Memory Event On Uart
