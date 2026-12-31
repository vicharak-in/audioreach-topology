# Copyright (c) 2026 Vicharak Computers Pvt. Ltd.
# SPDX-License-Identifier: BSD-3-Clause
#
# Axon Mini combined AudioReach topology:
#   MultiMedia1  -> Senary MI2S Playback (ES8388)
#   MultiMedia2  -> Senary MI2S Capture  (ES8388)
#   MultiMedia3  -> VA CODEC DMA Capture (LPASS DMIC)
#   MultiMedia4  -> DISPLAY_PORT_RX_0 (mdss_dp, USB-C DP audio)
#   MultiMedia5  -> DISPLAY_PORT_RX_1 (mdss_edp, on-board HDMI audio)
#
# Backend names must match the sound card link-name:
#   "Senary MI2S Playback"  -> SENARY_MI2S_RX (147)
#   "Senary MI2S Capture"   -> SENARY_MI2S_TX (148)
#   "VA Capture"            -> VA_CODEC_DMA_TX_0 (110)
#
# Playback data is LPI gpio12 (SD0). Capture data is LPI gpio13 (SD1).
# Shared bit clock and frame clock are LPI gpio10 and gpio11.
# VA DMICs use LPI gpio6-9 (VA_CODEC_DMA_TX_0).
#
# On QCS6490 the senary bit clock is lpass_audio_cc_ext_if2, and that
# port is WSA LPAIF interface 0. It is not core LPAIF interface 5.
include(`audioreach/audioreach.m4')
include(`audioreach/stream-subgraph.m4')
include(`audioreach/device-subgraph.m4')
include(`util/route.m4')
include(`util/mixer.m4')
include(`audioreach/tokens.m4')

dnl
dnl Playback MultiMedia1 (ES8388 / Senary MI2S RX)
dnl  ______________________________________________________
dnl |                    Sub Graph                         |
dnl | [WR_SH] -> [PCM DEC] -> [PCM CONV] -> [LOG] -> [VOL] |- Kcontrol
dnl |______________________________________________________|
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-vol-playback.m4, FRONTEND_DAI_MULTIMEDIA1,
	`S16_LE', 48000, 48000, 2, 2,
	0x00004001, 0x00004001, 0x00006001, `110000')

dnl
dnl Capture MultiMedia2 (ES8388 / Senary MI2S TX)
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-capture.m4, FRONTEND_DAI_MULTIMEDIA2,
	`S16_LE', 48000, 48000, 2, 2,
	0x00004003, 0x00004003, 0x00006020, `110000')

dnl
dnl Capture MultiMedia3 (LPASS VA DMIC)
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-capture.m4, FRONTEND_DAI_MULTIMEDIA3,
	`S16_LE', 48000, 48000, 1, 2,
	0x00004004, 0x00004004, 0x00006030, `110000')

dnl
dnl Playback MultiMedia4 (USB-C DisplayPort audio, mdss_dp -> DISPLAY_PORT_RX_0)
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-vol-playback.m4, FRONTEND_DAI_MULTIMEDIA4,
	`S16_LE', 48000, 48000, 2, 2,
	0x00004002, 0x00004002, 0x00006010, `110000')

dnl
dnl Playback MultiMedia5 (HDMI audio via eDP controller, mdss_edp -> DISPLAY_PORT_RX_1)
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-vol-playback.m4, FRONTEND_DAI_MULTIMEDIA5,
	`S16_LE', 48000, 48000, 2, 2,
	0x00004009, 0x00004009, 0x00006090, `110000')

dnl
dnl DisplayPort0 playback (mdss_dp, USB-C DP)
DEVICE_SG_ADD(audioreach/subgraph-device-display-port-playback.m4, `DISPLAY_PORT_RX_0', DISPLAY_PORT_RX_0,
	`S16_LE', 48000, 48000, 2, 2,
	0, 0, 0, DATA_FORMAT_FIXED_POINT,
	0x00004012, 0x00004012, 0x00006120, `DISPLAY_PORT_RX_0')

dnl
dnl DisplayPort1 playback (mdss_edp, on-board HDMI)
DEVICE_SG_ADD(audioreach/subgraph-device-display-port-playback.m4, `DISPLAY_PORT_RX_1', DISPLAY_PORT_RX_1,
	`S16_LE', 48000, 48000, 2, 2,
	0, 0, 0, DATA_FORMAT_FIXED_POINT,
	0x00004013, 0x00004013, 0x00006130, `DISPLAY_PORT_RX_1')

dnl
dnl Senary MI2S playback, SD0. This is the ES8388 playback route.
dnl The ES8388 splits it after the I2S pin: LOUT1/ROUT1 are the
dnl headphone jack, LOUT2/ROUT2 are the speaker. Those are codec
dnl pins, so they are routed in the board DTS, not in this graph.
dnl         ___________________
dnl        |   Sub Graph       |
dnl Mixer -| [LOG] -> [I2S EP] |
dnl        |___________________|
DEVICE_SG_ADD(audioreach/subgraph-device-i2s-playback.m4, `Senary', SENARY_MI2S_RX,
	`S16_LE', 48000, 48000, 2, 2,
	LPAIF_INTF_TYPE_WSA, I2S_INTF_TYPE_PRIMARY, SD_LINE_IDX_I2S_SD0, DATA_FORMAT_FIXED_POINT,
	0x00004005, 0x00004005, 0x00006050, `SENARY_MI2S_RX')

dnl
dnl Senary MI2S capture, SD1
DEVICE_SG_ADD(audioreach/subgraph-device-i2s-capture.m4, `Senary', SENARY_MI2S_TX,
	`S16_LE', 48000, 48000, 2, 2,
	LPAIF_INTF_TYPE_WSA, I2S_INTF_TYPE_PRIMARY, SD_LINE_IDX_I2S_SD1, DATA_FORMAT_FIXED_POINT,
	0x00004007, 0x00004007, 0x00006070, `SENARY_MI2S_TX', `SENARY_MI2S_TX')

dnl
dnl VA DMIC capture (VA_CODEC_DMA_TX_0)
DEVICE_SG_ADD(audioreach/subgraph-device-codec-dma-capture.m4, `VA_CODEC_DMA_TX_0', VA_CODEC_DMA_TX_0,
	`S16_LE', 48000, 48000, 1, 2,
	LPAIF_INTF_TYPE_VA, CODEC_INTF_IDX_TX0, 0, DATA_FORMAT_FIXED_POINT,
	0x00004008, 0x00004008, 0x00006080)

STREAM_DEVICE_PLAYBACK_MIXER(SENARY_MI2S_RX, ``SENARY_MI2S_RX'', ``MultiMedia1'')
STREAM_DEVICE_PLAYBACK_ROUTE(SENARY_MI2S_RX, ``SENARY_MI2S_RX Audio Mixer'', ``MultiMedia1, stream0.logger1'')

STREAM_DEVICE_PLAYBACK_MIXER(DISPLAY_PORT_RX_0, ``DISPLAY_PORT_RX_0'', ``MultiMedia4'')
STREAM_DEVICE_PLAYBACK_ROUTE(DISPLAY_PORT_RX_0, ``DISPLAY_PORT_RX_0 Audio Mixer'', ``MultiMedia4, stream3.logger1'')

STREAM_DEVICE_PLAYBACK_MIXER(DISPLAY_PORT_RX_1, ``DISPLAY_PORT_RX_1'', ``MultiMedia5'')
STREAM_DEVICE_PLAYBACK_ROUTE(DISPLAY_PORT_RX_1, ``DISPLAY_PORT_RX_1 Audio Mixer'', ``MultiMedia5, stream4.logger1'')

STREAM_DEVICE_CAPTURE_MIXER(FRONTEND_DAI_MULTIMEDIA2, ``SENARY_MI2S_TX'')
STREAM_DEVICE_CAPTURE_ROUTE(FRONTEND_DAI_MULTIMEDIA2, ``MultiMedia2 Mixer'', ``SENARY_MI2S_TX, device148.logger1'')

STREAM_DEVICE_CAPTURE_MIXER(FRONTEND_DAI_MULTIMEDIA3, ``VA_CODEC_DMA_TX_0'')
STREAM_DEVICE_CAPTURE_ROUTE(FRONTEND_DAI_MULTIMEDIA3, ``MultiMedia3 Mixer'', ``VA_CODEC_DMA_TX_0, device110.logger1'')
