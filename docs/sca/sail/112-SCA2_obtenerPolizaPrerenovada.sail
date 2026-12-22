=if(a!isNullOrEmpty(ri!numPoliza), null,
/**********************************************************************************
  [SCA2] Copia de SCA_obtenerPolizaPrerenovada v2.
  Llama a IConsultarPolizaPreRenovacion.obtenerPolizaPrerenovada (CORE7) y convierte
  el body SOAP al CDT MSSObtenerPolizaPrerenovada. Si la póliza no está en
  pre-renovación, el servicio devuelve un fault y el resultado es nulo.
***********************************************************************************/
a!localVariables(
  local!resultado: rule!SCAC_obtenerPolizaPrerenovadaIntegracion(
    host: cons!SCAC_VAL_HOST_CORE7,
    endpoint: "EVT21_NSE_CCFSAEmKLnConsultaPolizaPreRenovacion_HTTPRouter/IConsultarPolizaPreRenovacion",
    consulta: 'type!{http://ejb.cfsa.emklnconsultapolizaprerenovacion.app.mapfre.com/}MSEObtenerPolizaPrerenovada'(
      MSEObtenerPolizaPrerenovada: 'type!{http://ejb.cfsa.emklnconsultapolizaprerenovacion.app.mapfre.com/}mSEPObtenerPolizaPrerenovadaDTO'(
        pcodcia: ri!codCia,
        pnumpoliza: ri!numPoliza,
        pnumapli: 0,
        pmcasptotmp: "N",
        pmcaconsultaglobal: "S",
        pmcalk: "S"
      )
    )
  ),
  local!cdtTmp: xpathsnippet(index(local!resultado, "result", "body", null), "/*/soapenv:Body/*"),
  local!decimales: union(regexallmatches("[0-9]+,[0-9]+", local!cdtTmp), regexallmatches("[0-9]+,[0-9]+", local!cdtTmp)),
  local!substitutedText: reduce(
    substitute(_, _, _),
    local!cdtTmp,
    merge(local!decimales, substitute(local!decimales, ",", "."))
  ),
  torecord(local!substitutedText, 'type!{http://ejb.cfsa.emklnconsultapolizaprerenovacion.app.mapfre.com/}MSSObtenerPolizaPrerenovada'())
)
)
