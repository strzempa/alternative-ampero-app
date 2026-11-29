//go:build !windows

package main

import "errors"

// On macOS use helper/ampero-midi (Swift/CoreMIDI). This stub only keeps `go test` working elsewhere.
type stubBackend struct{}

var errWindowsOnly = errors.New("this helper is for Windows; on macOS build helper/ampero-midi")

func newBackend() midiBackend                                         { return stubBackend{} }
func (stubBackend) inputs() ([]string, error)                         { return nil, errWindowsOnly }
func (stubBackend) outputs() ([]string, error)                        { return nil, errWindowsOnly }
func (stubBackend) open(string, func([]byte)) (string, string, error) { return "", "", errWindowsOnly }
func (stubBackend) sendSysex([]byte) error                            { return errWindowsOnly }
func (stubBackend) sendShort([]byte) error                            { return errWindowsOnly }
func (stubBackend) close()                                            {}
