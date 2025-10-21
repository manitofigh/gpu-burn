#!/bin/bash
# Test script to demonstrate the -stts flag parsing bug
# This bug causes any argument starting with "-s" to be treated as "-stts"

echo "Testing the -stts flag bug..."
echo ""
echo "Test 1: Using '-something' (should be invalid but gets treated as -stts)"
echo "Command: ./gpu_burn -something 5 10"
echo "Expected: Should fail or ignore '-something'"
echo "Actual: Will treat '-something' as '-stts' and set timeout to 5 seconds"
echo ""

echo "Test 2: Using '-s' (should be invalid but gets treated as -stts)"
echo "Command: ./gpu_burn -s 10 5"
echo "Expected: Should fail or ignore '-s'"
echo "Actual: Will treat '-s' as '-stts' and set timeout to 10 seconds"
echo ""

echo "Test 3: Using correct '-stts' flag"
echo "Command: ./gpu_burn -stts 30 10"
echo "Expected: Should set timeout to 30 seconds"
echo "Actual: Works correctly"
echo ""

echo "The bug is at line 886 in gpu_burn-drv.cpp:"
echo "  strncmp(argv[i], \"-stts\", 2) == 0"
echo ""
echo "Should be:"
echo "  strncmp(argv[i], \"-stts\", 5) == 0"
echo "or use strcmp() for exact matching"
