#!/usr/bin/env python3
"""
Kali Linux Security MCP Server
A Model Context Protocol server providing penetration testing tools
"""

import json
import subprocess
import asyncio
import logging
from typing import Dict, List, Optional, Any
from pathlib import Path
import re
import socket
from urllib.parse import urlparse

from mcp import server
from mcp.types import Tool

# Setup logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class SecurityMCPServer:
    def __init__(self):
        self.server = server.Server("kali-security-mcp")
        self.setup_tools()

    def validate_target(self, target: str) -> bool:
        """Validate target input for basic security checks"""
        # Check for basic IP or hostname format
        if not target or len(target) > 253:
            return False
        
        # Basic regex for IP/hostname validation
        ip_pattern = r'^(?:(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(?:25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$'
        hostname_pattern = r'^(?:[a-zA-Z0-9](?:[a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\.)*[a-zA-Z0-9](?:[a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?$'
        
        # Check for private network ranges (safer for testing)
        try:
            addr = socket.gethostbyname(target)
            # Allow private ranges for testing: 10.x.x.x, 172.16-31.x.x, 192.168.x.x
            private_ranges = [
                (r'^10\.', 'Private Class A'),
                (r'^172\.(1[6-9]|2[0-9]|3[0-1])\.', 'Private Class B'),
                (r'^192\.168\.', 'Private Class C'),
                (r'^127\.', 'Loopback')
            ]
            
            for pattern, desc in private_ranges:
                if re.match(pattern, addr):
                    logger.info(f"Target {target} ({addr}) is in {desc} range - allowing")
                    return True
            
            logger.warning(f"Target {target} ({addr}) is not in a private range - blocking for security")
            return False
            
        except socket.gaierror:
            # If can't resolve, still do basic format check
            return bool(re.match(ip_pattern, target) or re.match(hostname_pattern, target))

    def setup_tools(self):
        """Setup MCP tools for security testing"""
        
        @self.server.call_tool()
        async def nmap_scan(target: str, scan_type: str = "basic", ports: str = None) -> List[Dict[str, Any]]:
            """
            Run nmap network scan on target
            
            Args:
                target: Target IP address or hostname
                scan_type: Type of scan (basic, stealth, service, vuln)
                ports: Port range to scan (e.g., "1-1000", "80,443,8080")
            """
            if not self.validate_target(target):
                raise ValueError("Target validation failed - only private networks allowed")
            
            # Build nmap command based on scan type
            cmd = ["nmap"]
            
            scan_configs = {
                "basic": ["-sn"],  # Ping scan
                "stealth": ["-sS", "-T4"],  # SYN stealth scan
                "service": ["-sV", "-T4"],  # Service version detection
                "vuln": ["--script", "vuln", "-T4"]  # Vulnerability scripts
            }
            
            if scan_type in scan_configs:
                cmd.extend(scan_configs[scan_type])
            else:
                cmd.extend(scan_configs["basic"])
            
            if ports and scan_type != "basic":
                cmd.extend(["-p", ports])
            
            cmd.append(target)
            
            try:
                logger.info(f"Running nmap command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
                
                return [{
                    "tool": "nmap",
                    "target": target,
                    "scan_type": scan_type,
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "Nmap scan timed out after 5 minutes"}]
            except Exception as e:
                return [{"error": f"Nmap scan failed: {str(e)}"}]

        @self.server.call_tool()
        async def nikto_scan(target: str, port: str = "80") -> List[Dict[str, Any]]:
            """
            Run Nikto web vulnerability scan
            
            Args:
                target: Target web server
                port: Port to scan (default: 80)
            """
            if not self.validate_target(target):
                raise ValueError("Target validation failed - only private networks allowed")
            
            cmd = ["nikto", "-h", f"{target}:{port}", "-Format", "txt"]
            
            try:
                logger.info(f"Running nikto command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
                
                return [{
                    "tool": "nikto",
                    "target": f"{target}:{port}",
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "Nikto scan timed out after 10 minutes"}]
            except Exception as e:
                return [{"error": f"Nikto scan failed: {str(e)}"}]

        @self.server.call_tool()
        async def dirb_scan(url: str, wordlist: str = None) -> List[Dict[str, Any]]:
            """
            Run DIRB directory brute force scan
            
            Args:
                url: Target URL
                wordlist: Custom wordlist path (optional)
            """
            parsed_url = urlparse(url)
            if not self.validate_target(parsed_url.hostname):
                raise ValueError("Target validation failed - only private networks allowed")
            
            cmd = ["dirb", url]
            
            if wordlist:
                cmd.append(wordlist)
            
            try:
                logger.info(f"Running dirb command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
                
                return [{
                    "tool": "dirb",
                    "target": url,
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "DIRB scan timed out after 10 minutes"}]
            except Exception as e:
                return [{"error": f"DIRB scan failed: {str(e)}"}]

        @self.server.call_tool()
        async def wpscan(url: str, enum_type: str = "p") -> List[Dict[str, Any]]:
            """
            Run WPScan WordPress vulnerability scan
            
            Args:
                url: WordPress site URL
                enumerate: What to enumerate (p=plugins, t=themes, u=users, ap=all plugins)
            """
            parsed_url = urlparse(url)
            if not self.validate_target(parsed_url.hostname):
                raise ValueError("Target validation failed - only private networks allowed")
            
            cmd = ["wpscan", "--url", url, "--enumerate", enum_type, "--format", "cli"]
            
            try:
                logger.info(f"Running wpscan command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
                
                return [{
                    "tool": "wpscan",
                    "target": url,
                    "enumerate": enumerate,
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "WPScan timed out after 10 minutes"}]
            except Exception as e:
                return [{"error": f"WPScan failed: {str(e)}"}]

        @self.server.call_tool()
        async def searchsploit(search_term: str) -> List[Dict[str, Any]]:
            """
            Search ExploitDB database using searchsploit
            
            Args:
                search_term: Term to search for exploits
            """
            # Sanitize search term
            if not search_term or len(search_term.strip()) < 2:
                raise ValueError("Search term must be at least 2 characters")
            
            # Remove potentially dangerous characters
            safe_term = re.sub(r'[^\w\s\-\.]', '', search_term.strip())
            
            cmd = ["searchsploit", "-t", safe_term]
            
            try:
                logger.info(f"Running searchsploit command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
                
                return [{
                    "tool": "searchsploit",
                    "search_term": safe_term,
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "Searchsploit timed out after 30 seconds"}]
            except Exception as e:
                return [{"error": f"Searchsploit failed: {str(e)}"}]

        @self.server.call_tool()
        async def whatweb(target: str) -> List[Dict[str, Any]]:
            """
            Run WhatWeb to identify web technologies
            
            Args:
                target: Target URL or IP address
            """
            if target.startswith(('http://', 'https://')):
                parsed_url = urlparse(target)
                if not self.validate_target(parsed_url.hostname):
                    raise ValueError("Target validation failed - only private networks allowed")
            else:
                if not self.validate_target(target):
                    raise ValueError("Target validation failed - only private networks allowed")
            
            cmd = ["whatweb", "-v", target]
            
            try:
                logger.info(f"Running whatweb command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
                
                return [{
                    "tool": "whatweb",
                    "target": target,
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "WhatWeb scan timed out after 1 minute"}]
            except Exception as e:
                return [{"error": f"WhatWeb scan failed: {str(e)}"}]

        @self.server.call_tool()
        async def gobuster_dir(url: str, wordlist: str = None) -> List[Dict[str, Any]]:
            """
            Run Gobuster directory brute force
            
            Args:
                url: Target URL
                wordlist: Custom wordlist path (optional, uses default if not provided)
            """
            parsed_url = urlparse(url)
            if not self.validate_target(parsed_url.hostname):
                raise ValueError("Target validation failed - only private networks allowed")
            
            # Use common wordlist if none specified
            if not wordlist:
                wordlist = "/usr/share/wordlists/dirb/common.txt"
            
            cmd = ["gobuster", "dir", "-u", url, "-w", wordlist, "-q"]
            
            try:
                logger.info(f"Running gobuster command: {' '.join(cmd)}")
                result = subprocess.run(cmd, capture_output=True, text=True, timeout=600)
                
                return [{
                    "tool": "gobuster",
                    "target": url,
                    "wordlist": wordlist,
                    "command": " ".join(cmd),
                    "returncode": result.returncode,
                    "stdout": result.stdout,
                    "stderr": result.stderr
                }]
                
            except subprocess.TimeoutExpired:
                return [{"error": "Gobuster scan timed out after 10 minutes"}]
            except Exception as e:
                return [{"error": f"Gobuster scan failed: {str(e)}"}]

        @self.server.list_tools()
        async def list_tools() -> List[Tool]:
            """List all available security tools"""
            return [
                Tool(
                    name="nmap_scan",
                    description="Network discovery and security auditing with Nmap",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "target": {
                                "type": "string",
                                "description": "Target IP address or hostname"
                            },
                            "scan_type": {
                                "type": "string",
                                "enum": ["basic", "stealth", "service", "vuln"],
                                "description": "Type of scan to perform"
                            },
                            "ports": {
                                "type": "string",
                                "description": "Port range (e.g., '1-1000', '80,443,8080')"
                            }
                        },
                        "required": ["target"]
                    }
                ),
                Tool(
                    name="nikto_scan",
                    description="Web vulnerability scanner",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "target": {
                                "type": "string",
                                "description": "Target web server"
                            },
                            "port": {
                                "type": "string",
                                "description": "Port to scan"
                            }
                        },
                        "required": ["target"]
                    }
                ),
                Tool(
                    name="dirb_scan",
                    description="Directory and file brute force scanner",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "url": {
                                "type": "string",
                                "description": "Target URL"
                            },
                            "wordlist": {
                                "type": "string",
                                "description": "Custom wordlist path"
                            }
                        },
                        "required": ["url"]
                    }
                ),
                Tool(
                    name="wpscan",
                    description="WordPress vulnerability scanner",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "url": {
                                "type": "string",
                                "description": "WordPress site URL"
                            },
                            "enumerate": {
                                "type": "string",
                                "description": "What to enumerate (p=plugins, t=themes, u=users)"
                            }
                        },
                        "required": ["url"]
                    }
                ),
                Tool(
                    name="searchsploit",
                    description="Search ExploitDB database",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "search_term": {
                                "type": "string",
                                "description": "Term to search for exploits"
                            }
                        },
                        "required": ["search_term"]
                    }
                ),
                Tool(
                    name="whatweb",
                    description="Web technology identification",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "target": {
                                "type": "string",
                                "description": "Target URL or IP address"
                            }
                        },
                        "required": ["target"]
                    }
                ),
                Tool(
                    name="gobuster_dir",
                    description="Directory and file brute force with Gobuster",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "url": {
                                "type": "string",
                                "description": "Target URL"
                            },
                            "wordlist": {
                                "type": "string",
                                "description": "Custom wordlist path"
                            }
                        },
                        "required": ["url"]
                    }
                )
            ]

    async def run(self):
        """Run the MCP server"""
        # For Docker, we'll run on all interfaces
        from mcp.server.stdio import stdio_server
        
        logger.info("Starting Kali Security MCP Server...")
        async with stdio_server() as (read_stream, write_stream):
            await self.server.run(read_stream, write_stream, self.server.create_initialization_options())

# Main execution
if __name__ == "__main__":
    import asyncio
    
    server_instance = SecurityMCPServer()
    asyncio.run(server_instance.run())
