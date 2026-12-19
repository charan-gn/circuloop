import 'dart:async';

import 'package:circuloop_web_client/circuloop_web_client.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../listings_repository.dart';

const _materialLabels = <String, String>{
  'pet_plastic': 'PET plastic',
  'cardboard': 'Cardboard',
  'metal_scrap': 'Metal scrap',
  'ewaste': 'E-waste',
  'used_cooking_oil': 'Used cooking oil',
  'textiles': 'Textiles',
  'furniture': 'Furniture',
  'agri_residue': 'Agri residue',
};

const _conditionLabels = <String, String>{
  'reusable': 'Reusable',
  'repairable': 'Repairable',
  'recycle_only': 'Recycle only',
};

String _materialLabel(String value) =>
    _materialLabels[value] ?? value.replaceAll('_', ' ');

String _conditionLabel(String value) =>
    _conditionLabels[value] ?? value.replaceAll('_', ' ');

String _formatTimestamp(int epochMs) {
  final date = DateTime.fromMillisecondsSinceEpoch(epochMs);
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${months[date.month - 1]} ${date.day}, '
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}

class BoardScreen extends StatefulWidget {
  const BoardScreen({
    super.key,
    required this.repository,
    this.pollInterval = const Duration(seconds: 3),
  });

  final ListingsRepository repository;
  final Duration? pollInterval;

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final _noteController = TextEditingController();
  final _weightController = TextEditingController();
  final _actorController = TextEditingController();
  final _senderNameController = TextEditingController(text: 'Guest');
  final _messageController = TextEditingController();
  final _messageScrollController = ScrollController();

  final String _senderId = 'web-${Uuid().v4()}';

  Timer? _pollTimer;
  List<ListingView> _listings = const [];
  List<ChatMessageView> _messages = const [];
  String? _selectedListingId;
  String _material = 'pet_plastic';
  String _condition = 'reusable';
  bool _loadingListings = true;
  bool _loadingMessages = false;
  bool _postingListing = false;
  bool _sendingMessage = false;
  bool _showChatOnNarrow = false;
  bool _pollInFlight = false;
  String? _boardError;
  String? _chatError;
  int _listingFetchGeneration = 0;
  int _messageRequestToken = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadListings());
    final interval = widget.pollInterval;
    if (interval != null) {
      _pollTimer = Timer.periodic(interval, (_) {
        unawaited(_poll());
      });
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _noteController.dispose();
    _weightController.dispose();
    _actorController.dispose();
    _senderNameController.dispose();
    _messageController.dispose();
    _messageScrollController.dispose();
    super.dispose();
  }

  ListingView? get _selectedListing {
    final selectedId = _selectedListingId;
    if (selectedId == null) return null;
    for (final listing in _listings) {
      if (listing.listingId == selectedId) return listing;
    }
    return null;
  }

  Future<void> _poll() async {
    if (_pollInFlight) return;
    _pollInFlight = true;
    try {
      await _loadListings();
      final listingId = _selectedListingId;
      if (listingId != null) {
        await _loadMessages(listingId: listingId);
      }
    } finally {
      _pollInFlight = false;
    }
  }

  Future<void> _loadListings({bool showSpinner = false}) async {
    final generation = ++_listingFetchGeneration;
    if (showSpinner && mounted) {
      setState(() {
        _loadingListings = true;
        _boardError = null;
      });
    }

    try {
      final listings = await widget.repository.listListings();
      if (!mounted || generation != _listingFetchGeneration) return;

      var selected = _selectedListingId;
      if (selected != null &&
          !listings.any((listing) => listing.listingId == selected)) {
        selected = listings.isEmpty ? null : listings.first.listingId;
      } else if (selected == null && listings.isNotEmpty) {
        selected = listings.first.listingId;
      }
      final selectionChanged = selected != _selectedListingId;

      setState(() {
        _listings = listings;
        _selectedListingId = selected;
        _boardError = null;
        _loadingListings = false;
        if (selectionChanged) {
          _messages = const [];
          _chatError = null;
          _loadingMessages = selected != null;
        }
      });

      if (selectionChanged && selected != null) {
        await _loadMessages(listingId: selected);
      }
    } catch (error) {
      if (!mounted || generation != _listingFetchGeneration) return;
      setState(() {
        _boardError = describeAppError(error);
        _loadingListings = false;
      });
    }
  }

  Future<void> _loadMessages({
    String? listingId,
    bool showSpinner = false,
  }) async {
    final targetId = listingId ?? _selectedListingId;
    if (targetId == null) return;
    final token = ++_messageRequestToken;

    if (showSpinner && mounted) {
      setState(() {
        _loadingMessages = true;
        _chatError = null;
      });
    }

    try {
      final messages = await widget.repository.listMessages(targetId);
      if (!mounted ||
          token != _messageRequestToken ||
          _selectedListingId != targetId) {
        return;
      }
      final changed = !_sameMessages(_messages, messages);
      setState(() {
        _messages = messages;
        _chatError = null;
        _loadingMessages = false;
      });
      if (changed) _scrollMessagesToBottom();
    } catch (error) {
      if (!mounted ||
          token != _messageRequestToken ||
          _selectedListingId != targetId) {
        return;
      }
      setState(() {
        _chatError = describeAppError(error);
        _loadingMessages = false;
      });
    }
  }

  bool _sameMessages(List<ChatMessageView> a, List<ChatMessageView> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].messageId != b[i].messageId ||
          a[i].body != b[i].body ||
          a[i].senderName != b[i].senderName ||
          a[i].senderId != b[i].senderId) {
        return false;
      }
    }
    return true;
  }

  void _scrollMessagesToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_messageScrollController.hasClients) return;
      _messageScrollController.jumpTo(
        _messageScrollController.position.maxScrollExtent,
      );
    });
  }

  void _selectListing(ListingView listing) {
    final changed = _selectedListingId != listing.listingId;
    setState(() {
      _selectedListingId = listing.listingId;
      _showChatOnNarrow = true;
      if (changed) {
        _messages = const [];
        _chatError = null;
        _loadingMessages = true;
      }
    });
    if (changed) {
      unawaited(_loadMessages(listingId: listing.listingId));
    }
  }

  Future<void> _submitListing() async {
    if (_postingListing) return;

    final weight = int.tryParse(_weightController.text.trim());
    if (weight == null || weight <= 0 || weight > 1000000) {
      _showSnack('Enter a whole weight between 1 and 1,000,000 kg.');
      return;
    }
    final note = _noteController.text.trim();
    if (note.length > 500) {
      _showSnack('Note must be 500 characters or fewer.');
      return;
    }
    final actorName = _actorController.text.trim();
    if (actorName.length > 80) {
      _showSnack('Name must be 80 characters or fewer.');
      return;
    }

    final draft = ListingDraft(
      listingId: Uuid().v4(),
      lotId: Uuid().v4(),
      material: _material,
      condition: _condition,
      weightKg: weight,
      note: note.isEmpty ? null : note,
      actorName: actorName.isEmpty ? null : actorName,
    );

    setState(() => _postingListing = true);
    try {
      final created = await widget.repository.createListing(draft);
      if (!mounted) return;
      _noteController.clear();
      _weightController.clear();
      setState(() {
        _postingListing = false;
        _listings = [
          created,
          ..._listings.where(
            (listing) => listing.listingId != created.listingId,
          ),
        ];
        _selectedListingId = created.listingId;
        _messages = const [];
        _chatError = null;
        _loadingMessages = true;
        _boardError = null;
      });
      _showSnack('Listing posted — it will relay across the mesh.');
      await _loadMessages(listingId: created.listingId);
      await _loadListings();
    } catch (error) {
      if (!mounted) return;
      setState(() => _postingListing = false);
      _showSnack(describeAppError(error));
    }
  }

  Future<void> _submitMessage() async {
    if (_sendingMessage) return;

    final listingId = _selectedListingId;
    if (listingId == null) return;

    final body = _messageController.text.trim();
    if (body.isEmpty) {
      _showSnack('Write a message first.');
      return;
    }
    if (body.length > 2000) {
      _showSnack('Message must be 2,000 characters or fewer.');
      return;
    }
    final senderName = _senderNameController.text.trim();
    if (senderName.length > 80) {
      _showSnack('Your name must be 80 characters or fewer.');
      return;
    }

    final draft = MessageDraft(
      messageId: Uuid().v4(),
      senderId: _senderId,
      senderName: senderName.isEmpty ? 'Guest' : senderName,
      body: body,
    );

    setState(() => _sendingMessage = true);
    try {
      final sent = await widget.repository.sendMessage(listingId, draft);
      if (!mounted) return;
      _messageController.clear();
      setState(() {
        _sendingMessage = false;
        if (_selectedListingId == listingId) {
          if (!_messages.any(
            (message) => message.messageId == sent.messageId,
          )) {
            _messages = [..._messages, sent];
          }
          _chatError = null;
          _loadingMessages = false;
        }
        _listings = _listings
            .map(
              (listing) => listing.listingId == listingId
                  ? listing.copyWith(
                      messageCount: listing.messageCount + 1,
                      lastMessageAt: sent.ts,
                    )
                  : listing,
            )
            .toList(growable: false);
      });
      _scrollMessagesToBottom();
      unawaited(_loadMessages(listingId: listingId));
      unawaited(_loadListings());
    } catch (error) {
      if (!mounted) return;
      setState(() => _sendingMessage = false);
      _showSnack(describeAppError(error));
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.colorScheme.outlineVariant),
        ),
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.recycling_rounded,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CircuLoop',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Community listings · relayed across the mesh',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Refresh listings and chat',
              onPressed: () => unawaited(_poll()),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loadingListings && _listings.isEmpty) {
      return const _CenterState(
        icon: Icons.hourglass_top_rounded,
        title: 'Loading listings',
        subtitle: 'Connecting to the CircuLoop relay…',
        loading: true,
      );
    }
    if (_boardError != null && _listings.isEmpty) {
      return _CenterState(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load listings',
        subtitle: _boardError!,
        action: FilledButton.icon(
          onPressed: () {
            unawaited(_loadListings(showSpinner: true));
          },
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        if (wide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: _buildBoardPane(context)),
                const SizedBox(width: 20),
                Expanded(flex: 4, child: _buildChatPane(context)),
              ],
            ),
          );
        }

        if (_showChatOnNarrow && _selectedListing != null) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: _buildChatPane(
              context,
              onBack: () {
                setState(() => _showChatOnNarrow = false);
              },
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(12),
          child: _buildBoardPane(context),
        );
      },
    );
  }

  Widget _buildBoardPane(BuildContext context) {
    final listingCount = _listings.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaneHeader(
          title: 'Listing board',
          subtitle: listingCount == 0
              ? 'No listings yet — post the first one.'
              : '$listingCount listing${listingCount == 1 ? '' : 's'} available',
        ),
        if (_boardError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ErrorBanner(
              message: _boardError!,
              onRetry: () => unawaited(_poll()),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildNewListingCard(context),
                const SizedBox(height: 16),
                if (_listings.isEmpty)
                  const _EmptyListingsCard()
                else
                  ..._listings.map(
                    (listing) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ListingCard(
                        listing: listing,
                        selected: listing.listingId == _selectedListingId,
                        onTap: () => _selectListing(listing),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewListingCard(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const Key('new-listing-card'),
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.add_circle_outline_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Post a listing',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Listings sync through the ledger and relay across connected mesh devices.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String>(
                    key: const Key('material-dropdown'),
                    initialValue: _material,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Material'),
                    items: _materialLabels.entries
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _postingListing
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _material = value);
                            }
                          },
                  ),
                ),
                SizedBox(
                  width: 190,
                  child: DropdownButtonFormField<String>(
                    key: const Key('condition-dropdown'),
                    initialValue: _condition,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Condition'),
                    items: _conditionLabels.entries
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _postingListing
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _condition = value);
                            }
                          },
                  ),
                ),
                SizedBox(
                  width: 140,
                  child: TextField(
                    key: const Key('weight-field'),
                    controller: _weightController,
                    enabled: !_postingListing,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('actor-field'),
              controller: _actorController,
              enabled: !_postingListing,
              maxLength: 80,
              decoration: const InputDecoration(
                labelText: 'Your name or organisation (optional)',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('note-field'),
              controller: _noteController,
              enabled: !_postingListing,
              maxLines: 2,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Condition, pickup details, quantity…',
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                key: const Key('post-listing-button'),
                onPressed: _postingListing
                    ? null
                    : () => unawaited(_submitListing()),
                icon: _postingListing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_rounded),
                label: Text(_postingListing ? 'Posting…' : 'Post listing'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatPane(BuildContext context, {VoidCallback? onBack}) {
    final listing = _selectedListing;
    if (listing == null) {
      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: const _CenterState(
          icon: Icons.forum_outlined,
          title: 'Select a listing',
          subtitle: 'Each listing has its own chat thread.',
        ),
      );
    }

    final theme = Theme.of(context);
    final actorName = listing.actorName;
    final note = listing.note;
    return Card(
      key: const Key('chat-panel'),
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(onBack != null ? 4 : 16, 10, 8, 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.55,
              ),
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                if (onBack != null)
                  IconButton(
                    key: const Key('chat-back-button'),
                    tooltip: 'Back to listings',
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chat · ${_materialLabel(listing.material)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${listing.weightKg} kg · '
                        '${_conditionLabel(listing.condition)}'
                        '${actorName != null && actorName.isNotEmpty ? ' · $actorName' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh chat',
                  onPressed: _loadingMessages
                      ? null
                      : () {
                          unawaited(
                            _loadMessages(
                              listingId: listing.listingId,
                              showSpinner: true,
                            ),
                          );
                        },
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                ),
              ],
            ),
          ),
          if (note != null && note.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              color: theme.colorScheme.surfaceContainerLow,
              child: Text(
                note,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
          Expanded(child: _buildMessages(context)),
          _buildComposer(context),
        ],
      ),
    );
  }

  Widget _buildMessages(BuildContext context) {
    final theme = Theme.of(context);
    if (_loadingMessages && _messages.isEmpty) {
      return const _CenterState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'Loading chat',
        subtitle: 'Fetching messages for this listing…',
        loading: true,
      );
    }
    if (_chatError != null && _messages.isEmpty) {
      return _CenterState(
        icon: Icons.sync_problem_rounded,
        title: 'Could not load chat',
        subtitle: _chatError!,
        action: OutlinedButton.icon(
          onPressed: () {
            unawaited(_loadMessages(showSpinner: true));
          },
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      );
    }
    if (_messages.isEmpty) {
      return const _CenterState(
        icon: Icons.forum_outlined,
        title: 'No messages yet',
        subtitle: 'Ask a pickup question or coordinate handover here.',
      );
    }

    return ListView.builder(
      controller: _messageScrollController,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      itemCount: _messages.length + (_chatError != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (_chatError != null && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ErrorBanner(
              message: _chatError!,
              onRetry: () => unawaited(_loadMessages()),
            ),
          );
        }
        final message = _messages[index - (_chatError != null ? 1 : 0)];
        final isMine = message.senderId == _senderId;
        final bubbleColor = isMine
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest;
        final foreground = isMine
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface;
        return Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 430),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(14),
                topRight: const Radius.circular(14),
                bottomLeft: Radius.circular(isMine ? 14 : 4),
                bottomRight: Radius.circular(isMine ? 4 : 14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        message.senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isMine
                              ? foreground.withValues(alpha: 0.9)
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatTimestamp(message.createdAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isMine
                            ? foreground.withValues(alpha: 0.75)
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  message.body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildComposer(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('sender-name-field'),
            controller: _senderNameController,
            enabled: !_sendingMessage,
            maxLength: 80,
            decoration: const InputDecoration(
              labelText: 'Chatting as',
              counterText: '',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('message-field'),
                  controller: _messageController,
                  enabled: !_sendingMessage,
                  minLines: 1,
                  maxLines: 3,
                  maxLength: 2000,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => unawaited(_submitMessage()),
                  decoration: const InputDecoration(
                    hintText: 'Message about this listing…',
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Send message',
                child: FilledButton(
                  key: const Key('send-message-button'),
                  onPressed: _sendingMessage
                      ? null
                      : () => unawaited(_submitMessage()),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: _sendingMessage
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaneHeader extends StatelessWidget {
  const _PaneHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.selected,
    required this.onTap,
  });

  final ListingView listing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actorName = listing.actorName;
    final note = listing.note;
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.45)
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('listing-card-${listing.listingId}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _materialLabel(listing.material),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Pill(
                    label: '${listing.weightKg} kg',
                    background: theme.colorScheme.secondaryContainer,
                    foreground: theme.colorScheme.onSecondaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Pill(
                    label: _conditionLabel(listing.condition),
                    background: theme.colorScheme.tertiaryContainer,
                    foreground: theme.colorScheme.onTertiaryContainer,
                  ),
                  if (actorName != null && actorName.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          actorName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  Text(
                    _formatTimestamp(listing.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (note != null && note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(note, style: theme.textTheme.bodyMedium),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    listing.messageCount == 0
                        ? 'Start a chat'
                        : '${listing.messageCount} message'
                              '${listing.messageCount == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    selected ? 'Chat selected' : 'Open chat',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _CenterState extends StatelessWidget {
  const _CenterState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.loading = false,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool loading;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: CircularProgressIndicator(),
                )
              else
                Icon(
                  icon,
                  size: 42,
                  color: theme.colorScheme.primary,
                ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 16),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyListingsCard extends StatelessWidget {
  const _EmptyListingsCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 34,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            'No listings on the board yet',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Post a reusable material above. Devices on the mesh relay it even when the network drops.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
